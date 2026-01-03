# 🚀 Social Authentication Implementation TODO

## Priority Order

### ✅ COMPLETED
- Enterprise architecture document created
- User entity extended with provider types
- Repository interface methods added
- Apple Sign-In implementation (needs testing)

### 🔴 IMMEDIATE (Next Steps)
1. **Run freezed code generation** 
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

2. **Create Google Sign-In wrapper for 7.x**
   - Package has breaking changes
   - Need to study new API thoroughly  
   - Implement proper initialization flow

3. **Test Apple Sign-In on iOS device**
   - Configure Apple Developer Portal
   - Add Service ID
   - Test on physical device

4. **Implement repository methods**
   - signInWithGoogle()
   - signInWithApple()
   - linkGoogleAccount()
   - linkAppleAccount()
   - unlinkProvider()

### 🟡 MEDIUM PRIORITY
5. **Create Use Cases**
   - SignInWithGoogleUseCase
   - SignInWithAppleUseCase
   - LinkProviderUseCase

6. **Build UI Components**
   - Social auth buttons
   - Loading states
   - Error messages

7. **Add State Management**
   - Riverpod providers
   - Auth state notifier

### 🟢 LOW PRIORITY
8. **Testing**
   - Unit tests
   - Widget tests
   - Integration tests

9. **Documentation**
   - API documentation
   - Usage examples
   - Configuration guides

10. **Analytics & Monitoring**
    - Track sign-in events
    - Error monitoring
    - Performance metrics

## Known Issues

###  Google Sign-In 7.x API Changes
**Problem:** The package completely changed its API
**Impact:** Current code won't compile
**Solution Options:**
1. Use older version (6.x) - NOT RECOMMENDED
2. Implement new 7.x API correctly - RECOMMENDED
3. Wait for better documentation - NOT VIABLE

**Recommended Approach:**
Study the new API and create a proper wrapper service

### 2. Freezed Code Generation
**Problem:** Generated files are outdated
**Impact:** Compilation errors for User entity
**Solution:** Run build_runner

### 3. Apple Sign-In Configuration
**Problem:** Needs Apple Developer Portal setup
**Impact:** Won't work until configured
**Solution:** Follow Apple Developer setup guide

## Next Session Goals

1. Run code generation
2. Fix Google Sign-In implementation
3. Test Apple Sign-In
4. Complete repository implementation
5. Create basic UI

## File Changes Needed

- ✅ `/lib/features/authentication/domain/entities/user.dart` - Updated
- ✅ `/lib/features/authentication/domain/repositories/auth_repository.dart` - Updated
- ✅ `/lib/features/authentication/data/services/firebase_auth_service.dart` - Partial (Apple done)
- ⏳ `/lib/features/authentication/data/repositories/auth_repository_impl.dart` - Needs implementation
- ⏳ `/lib/features/authentication/domain/usecases/social_auth_usecases.dar` - Needs creation
- ⏳ `/lib/features/authentication/presentation/widgets/social_auth_buttons.dart` - Needs creation

## Configuration Files Needed

### iOS (ios/Runner/Info.plist)
- Add URL schemes for Google
- Configure Apple Sign-In capability

### Android (android/app/build.gradle)
- Add Google Sign-In dependencies
- Configure SHA certificates

### Firebase Console
- Enable Google Sign-In provider
- Enable Apple Sign-In provider  
- Configure OAuth redirect URIs

###  Apple Developer Portal
- Create Service ID
- Configure Sign In with Apple
- Add redirect URIs

---

**Last Updated:** 2026-01-02
**Status:** IN PROGRESS
