/// Exact PocketBase collection names from `pb_schema/gulyai_gorod_collections.json`.
abstract final class GulyaiCollections {
  // Users & auth
  static const users = 'users';
  static const avatars = 'avatars';
  static const legalAgreements = 'legal_agreements';
  static const verificationCodes = 'verification_codes';

  // Partners & cabinets
  static const partners = 'partners';
  static const partnerMembers = 'partner_members';
  static const partnerDetails = 'partner_details';
  static const partnerLocations = 'partner_locations';
  static const partnerFiles = 'partner_files';

  // Quests, routes, missions & progress
  static const routes = 'routes';
  static const routePoints = 'route_points';
  static const missions = 'missions';
  static const userProgress = 'user_progress';
  static const userPointCheckins = 'user_point_checkins';

  // Discounts, QR & economy
  static const discounts = 'discounts';
  static const discountRedemptions = 'discount_redemptions';
  static const transactions = 'transactions';
  static const moderationLogs = 'moderation_logs';
}
