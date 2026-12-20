// Progress & GPS check-in routes: /api/gulyai/progress/{start,check-in}

routerAdd("POST", "/api/gulyai/progress/start", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const user = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};
  const entityType = String(body.entity_type || "");
  const routeId = String(body.route_id || "").trim();
  const missionId = String(body.mission_id || "").trim();

  if (entityType !== "route" && entityType !== "mission") {
    throw new BadRequestError("entity_type должен быть route или mission.");
  }
  if (entityType === "route" && (!routeId || missionId)) {
    throw new BadRequestError("Для route укажите только route_id.");
  }
  if (entityType === "mission" && (!missionId || routeId)) {
    throw new BadRequestError("Для mission укажите только mission_id.");
  }

  let progressId = "";
  e.app.runInTransaction((txApp) => {
    const filter =
      entityType === "route"
        ? "user_id = {:uid} && route_id = {:eid}"
        : "user_id = {:uid} && mission_id = {:eid}";
    const eid = entityType === "route" ? routeId : missionId;
    const existing = txApp.findRecordsByFilter("user_progress", filter, "", 1, 0, {
      uid: user.id,
      eid,
    });
    if (existing.length > 0) {
      progressId = existing[0].id;
      return;
    }

    if (entityType === "route") {
      const route = txApp.findRecordById("routes", routeId);
      if (route.getString("status") !== "published" || !h.isPartnerActive(txApp, route.getString("partner_id"))) {
        throw new BadRequestError("Маршрут недоступен.");
      }
    } else {
      const mission = txApp.findRecordById("missions", missionId);
      if (mission.getString("status") !== "published" || !h.isPartnerActive(txApp, mission.getString("partner_id"))) {
        throw new BadRequestError("Миссия недоступна.");
      }
    }

    const rec = new Record(txApp.findCollectionByNameOrId("user_progress"));
    rec.set("user_id", user.id);
    rec.set("entity_type", entityType);
    if (entityType === "route") rec.set("route_id", routeId);
    if (entityType === "mission") rec.set("mission_id", missionId);
    rec.set("status", "in_progress");
    rec.set("started_at", h.nowUtcIso());
    txApp.save(rec);
    progressId = rec.id;
  });

  return e.json(200, { progress_id: progressId, entity_type: entityType });
});

routerAdd("POST", "/api/gulyai/progress/check-in", (e) => {
  const h = require(`${__hooks}/lib/helpers.js`);
  const user = h.requireActiveAuth(e);
  const body = e.requestInfo().body || {};
  const progressId = String(body.progress_id || "").trim();
  const lat = Number(body.lat);
  const lng = Number(body.lng);

  if (!progressId || !h.isValidCoords(lat, lng)) {
    throw new BadRequestError("Неверные параметры отметки или координаты.");
  }

  let response = {};
  e.app.runInTransaction((txApp) => {
    const progress = txApp.findRecordById("user_progress", progressId);
    if (progress.getString("user_id") !== user.id) {
      throw new ForbiddenError("Нет доступа к этому прохождению.");
    }
    if (progress.getString("status") !== "in_progress") {
      throw new BadRequestError("Задание уже завершено.");
    }

    const entityType = progress.getString("entity_type");
    let completed = false;
    let rewardCoins = 0;

    if (entityType === "mission") {
      const mission = txApp.findRecordById("missions", progress.getString("mission_id"));
      const radius = Number(mission.get("radius_m")) || 50;
      const dist = h.distanceMeters(lat, lng, Number(mission.get("lat")), Number(mission.get("lng")));
      if (dist > radius) {
        throw new BadRequestError("Вы вне радиуса миссии.");
      }
      completed = true;
      rewardCoins = Number(mission.get("reward_coins")) || 0;
    } else {
      const routeId = progress.getString("route_id");
      const route = txApp.findRecordById("routes", routeId);
      const points = txApp.findRecordsByFilter(
        "route_points",
        "route_id = {:rid}",
        "order_index",
        500,
        0,
        { rid: routeId }
      );
      if (points.length === 0) throw new BadRequestError("У маршрута нет точек.");

      const checkins = txApp.findRecordsByFilter(
        "user_point_checkins",
        "progress_id = {:pid}",
        "",
        500,
        0,
        { pid: progressId }
      );
      const visited = {};
      for (const c of checkins) visited[c.getString("point_id")] = true;
      const nextPoint = points.find((p) => !visited[p.id]);
      if (!nextPoint) throw new BadRequestError("Все точки маршрута уже отмечены.");

      const radius = Number(nextPoint.get("radius_m")) || 50;
      const dist = h.distanceMeters(lat, lng, Number(nextPoint.get("lat")), Number(nextPoint.get("lng")));
      if (dist > radius) {
        throw new BadRequestError("Вы ещё не рядом со следующей точкой маршрута.");
      }

      const checkin = new Record(txApp.findCollectionByNameOrId("user_point_checkins"));
      checkin.set("progress_id", progressId);
      checkin.set("point_id", nextPoint.id);
      checkin.set("checked_in_at", h.nowUtcIso());
      txApp.save(checkin);

      if (checkins.length + 1 >= points.length) {
        completed = true;
        rewardCoins = Number(route.get("reward_coins")) || 0;
      }
      response.point_id = nextPoint.id;
      response.checked_in_count = checkins.length + 1;
      response.total_points = points.length;
    }

    if (completed) {
      progress.set("status", "completed");
      progress.set("completed_at", h.nowUtcIso());
      txApp.save(progress);

      if (rewardCoins > 0) {
        const tx = new Record(txApp.findCollectionByNameOrId("transactions"));
        tx.set("user_id", user.id);
        tx.set("amount", rewardCoins);
        tx.set("type", entityType === "route" ? "route_reward" : "mission_reward");
        tx.set("progress_id", progressId);
        tx.set("reason", entityType === "route" ? "Награда за маршрут" : "Награда за миссию");
        txApp.save(tx);

        const freshUser = txApp.findRecordById("users", user.id);
        freshUser.set("balance", (Number(freshUser.get("balance")) || 0) + rewardCoins);
        txApp.save(freshUser);
      }
    }

    response.status = completed ? "completed" : "in_progress";
    response.reward_coins = completed ? rewardCoins : 0;
  });

  return e.json(200, response);
});
