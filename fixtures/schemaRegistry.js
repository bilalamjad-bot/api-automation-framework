// Maps the schema names used in feature files (`the response should match the
// "X" schema`) to the fixture modules. Add an entry here whenever you add a
// new fixtures/<name>Schema.js file.
module.exports = {
  user: require('./userSchema'),
  importToken: require('./importTokenSchema'),
  premiumSignup: require('./premiumSignupSchema'),
  userProfile: require('./userProfileSchema'),
  dwmAttributes: require('./dwmAttributesSchema'),
  dwmAck: require('./dwmAckSchema'),
  dwmBreaches: require('./dwmBreachesSchema'),
  dwmUserPreferences: require('./dwmUserPreferencesSchema'),
  dwmNotifications: require('./dwmNotificationsSchema'),
  dwmBreachRecommendation: require('./dwmBreachRecommendationSchema'),
};
