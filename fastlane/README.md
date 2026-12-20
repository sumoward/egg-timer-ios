# App Store release preparation

`metadata/en-US` holds the English listing draft. The privacy and support URLs must be live and reachable without signing in before submission. The App Store icon is the collection's [egg illustration](https://github.com/sumoward/egg-timer-site/blob/main/assets/egg.svg), rendered on an opaque warm background.

Capture current screenshots on iPhone and iPad using the generated Xcode project. Confirm the bundled `PrivacyInfo.xcprivacy` appears in the archive, finalise App Privacy and age rating in App Store Connect, then sign an archive with the owner's distribution team. The CI simulator build does not need a team; it is not a distribution archive.
