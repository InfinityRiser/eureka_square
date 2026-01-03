# Phone Authentication - Simple Fix

## THE REAL ISSUE

Firebase Phone Auth on iOS Simulator uses web reCAPTCHA which causes `/link` redirect.
This breaks the screen state.

## THE SIMPLE SOLUTION

Make `/link` route completely invisible and instantly return WITHOUT creating new screen.

## Files to modify:

1. **app_router.dart** - Make `/link` route return immediately
2. **phone_auth_screen.dart** - Remove all complex state restoration logic

The key: KEEP IT SIMPLE. Don't navigate, don't recreate screen.
