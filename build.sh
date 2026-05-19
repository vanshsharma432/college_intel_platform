#!/bin/bash

# 1. Install Flutter if it doesn't exist
if [ -d "flutter" ]; then
  cd flutter && git pull && cd ..
else
  git clone https://github.com/flutter/flutter.git
fi

# 2. Enable web configuration
./flutter/bin/flutter config --enable-web

# 3. Run the Flutter build with your environment variables
./flutter/bin/flutter build web --release --dart-define=FIREBASE_ANDROID_API_KEY="AIzaSyD_CeAcFpozp-BD1Rq6qVp86PmsZJzzaxg" --dart-define=FIREBASE_WEB_API_KEY="AIzaSyAPr4on8rpN5l4bOL7uBNVlWAg0spMYqfs" --dart-define=FIREBASE_ANDROID_API_KEY="AIzaSyBxpzoSKW-RUZiQbtQpFPsbi7ol1dnIT_c"
