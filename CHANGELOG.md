## 0.1.2 - 2026-01-26

### 📝 Documentation Polish

#### Fixed
- ✅ Updated all version references to 0.1.2

---

## 0.1.1 - 2026-01-26

### 📝 Documentation Updates

#### Improved
- ✅ Clarified NADRA Verisys institutional access requirements in Prerequisites section
- ✅ Updated disclaimer to emphasize restricted service nature
- ✅ Corrected information about sandbox environment and test data access
- ✅ Added accurate contact information for obtaining NADRA API access
- ✅ Updated example app with clearer API credential notes
- ✅ Removed reference to non-existent public registration portal

#### Important Note
NADRA Verisys is a B2B service available only to regulated institutional clients. API access must be obtained through formal agreement with NADRA.

---

## 0.1.0 - 2026-01-26

### 🎉 Initial Release

#### Features
- ✅ CNIC verification with NADRA Verisys API
- ✅ Biometric verification support (fingerprint)
- ✅ Transaction history tracking
- ✅ Production and sandbox environment support
- ✅ Type-safe models with comprehensive documentation
- ✅ Error handling with custom exceptions
- ✅ Async/await API with Future-based methods
- ✅ CNIC format validation and formatting
- ✅ Configurable timeout and custom base URL support

#### Models
- `VerificationRequest` - Request model for CNIC verification
- `VerificationResponse` - Response model with verification results
- `CitizenData` - Citizen information from NADRA
- `VerificationStatus` - Enum for verification status
- `VerisysException` - Custom exception for API errors

#### Services
- `VerisysClient` - Main API client for NADRA Verisys integration

#### Platform Support
- Android ✅
- iOS ✅
- Web ✅
- Windows ✅
- macOS ✅
- Linux ✅

#### Documentation
- Comprehensive README with examples
- API reference documentation
- Quick start guide
- Error handling examples
- Testing guidelines
