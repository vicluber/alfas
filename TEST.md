# Testing Checklist - Controller Refactoring Impact

## Overview
This document provides a comprehensive testing checklist to verify that the controller refactoring (extracting business logic into services) hasn't broken any existing functionality. All tests should be performed to ensure system stability.

---

## 🚨 Critical Path Testing (HIGH PRIORITY)

### 1. Agency Sale Creation Workflow
**Controller**: `AgencyController::createSale()` ➜ **Service**: `SaleService`

#### **Test Case 1.1: Basic Plan Sale Creation**
```
✅ Test Steps:
1. Login as agency user
2. Navigate to create sale page (/sales/create-sale)
3. Fill out sale form with valid data:
   - Client email: test@example.com
   - Price: $100.00
   - Invoice number: INV-TEST-001
   - Start date: Future date
   - End date: After start date
   - Destination: Valid city
   - Client address: Complete address data
4. Submit form

✅ Expected Results:
- Sale created successfully (HTTP 201)
- Invoice record created in database
- Plan record created with correct data
- Revenue distributions created automatically
- Email sent to client (check logs/mail catch)
- Response includes sale_id, invoice, and plan data
```

#### **Test Case 1.2: Sale Creation with File Upload**
```
✅ Test Steps:
1. Follow Test Case 1.1 but include file upload
2. Attach valid file (PDF, image, etc.)
3. Submit form

✅ Expected Results:
- File stored correctly in storage/app
- File record created in database
- Plan linked to file_id
- File accessible via plan relationship
```

#### **Test Case 1.3: Sale Creation Error Handling**
```
✅ Test Invalid Scenarios:
- Missing required fields (email, price, dates)
- Invalid email format
- Negative price
- End date before start date
- Invalid file format (if applicable)

✅ Expected Results:
- Appropriate error messages returned
- No partial data created in database
- HTTP 400/422 status codes
- Database remains consistent (no orphan records)
```

---

### 2. MercadoPago Payment Processing
**Controller**: `PurchaseController::mercadoPagoCallback()` ➜ **Service**: `PaymentProcessingService`

#### **Test Case 2.1: Successful Payment Callback**
```
✅ Test Steps:
1. Create a product purchase through MercadoPago
2. Complete payment in MercadoPago sandbox
3. Verify callback endpoint receives payment_id
4. Check payment processing

✅ Expected Results:
- Payment validated with MercadoPago API
- Invoice created with correct buyer/seller
- MercadoPago transaction record created
- Purchase record created and linked
- Correct HTTP response returned
```

#### **Test Case 2.2: Payment Callback Error Scenarios**
```
✅ Test Invalid Scenarios:
- Missing payment_id parameter
- Invalid payment_id
- Payment not approved in MercadoPago
- Invalid external_reference data
- User not found
- Product not found

✅ Expected Results:
- Appropriate error messages
- No partial records created
- HTTP 400 status codes
- System remains stable
```

#### **Test Case 2.3: Payment Data Integrity**
```
✅ Verify Data Accuracy:
- Invoice total matches payment amount
- Buyer person correctly identified
- Seller person correctly identified from product business
- Purchase quantity and product_id correct
- MercadoPago transaction details stored accurately
```

---

### 3. Agency Agreement Creation
**Controller**: `AgencyController::createAgreement()` ➜ **Service**: `AgreementService`

#### **Test Case 3.1: Basic Agreement Creation**
```
✅ Test Steps:
1. Login as agency user
2. Navigate to create agreement page
3. Fill out agreement form:
   - Host email: host@example.com
   - Start date: Future date
   - End date: After start date
   - Profitable: true/false
4. Submit form

✅ Expected Results:
- Agreement created successfully
- Token generated for agreement
- Email sent to host
- Agreement marked as not accepted initially
- Correct HTTP 201 response
```

#### **Test Case 3.2: Agreement Validation**
```
✅ Test Business Rules:
- Duplicate agreement prevention (same email + overlapping dates)
- Date validation (end after start)
- Email format validation
- Required field validation

✅ Expected Results:
- Validation errors properly returned
- No duplicate agreements created
- Clear error messages for business rule violations
```

---

## 🔄 Dependency & Integration Testing (MEDIUM PRIORITY)

### 4. Service Dependencies
#### **Test Case 4.1: Service Injection**
```
✅ Verify Service Dependencies:
- SaleService receives RevenueDistributionService
- PaymentProcessingService receives MercadoPagoService
- AgreementService has no external dependencies
- All services properly injected via constructor
```

#### **Test Case 4.2: Revenue Distribution Integration**
```
✅ Test Steps:
1. Create a plan sale
2. Verify revenue distribution service called
3. Check revenue_distributions table

✅ Expected Results:
- Revenue distributions created automatically
- Correct percentages applied
- Proper person assignments (agent, business, platform)
- Status set to 'pending' initially
```

### 5. Email System Integration
#### **Test Case 5.1: Email Sending**
```
✅ Test Email Scenarios:
- Plan invitation emails (from SaleService)
- Agreement invitation emails (from AgreementService)
- Email queue processing (if using queues)

✅ Verification:
- Check mail logs
- Verify email content correctness
- Confirm email delivery (sandbox/mailtrap)
```

### 6. File Handling Integration
#### **Test Case 6.1: File Processing**
```
✅ Test File Operations:
- File upload through SaleService
- File storage in correct location
- File record creation in database
- File association with plan
- File accessibility after creation
```

---

## 📊 Data Integrity Testing (MEDIUM PRIORITY)

### 7. Database Transaction Integrity
#### **Test Case 7.1: Transaction Rollback**
```
✅ Simulate Failure Scenarios:
- Database connection lost during sale creation
- Email service failure during agreement creation
- Invalid data causing service exceptions

✅ Expected Results:
- Complete transaction rollback
- No partial records in database
- System returns to previous state
- Appropriate error messages returned
```

#### **Test Case 7.2: Foreign Key Relationships**
```
✅ Verify Relationship Integrity:
- Invoice → Plan relationship
- Plan → File relationship
- Agreement → Agency relationship
- Purchase → Invoice relationship
- MercadoPagoInvoice → Invoice relationship
```

### 8. Authentication & Authorization
#### **Test Case 8.1: Role-Based Access**
```
✅ Test User Permissions:
- Agency users can create sales and agreements
- Business users cannot access agency endpoints
- Unauthenticated users receive 401 errors
- Users without proper roles receive 403 errors
```

#### **Test Case 8.2: User Context**
```
✅ Verify User Data:
- Correct agency_id retrieved from authenticated user
- Person_id correctly identified for sales
- User permissions properly checked
```

---

## 🎯 API Endpoint Testing (HIGH PRIORITY)

### 9. HTTP Response Validation
#### **Test Case 9.1: Response Structure**
```
✅ Verify Response Formats:
POST /agency/createSale
- Status: 201 on success, 500 on error
- Structure: { sale_id, message, invoice, plan }
- Content-Type: application/json

POST /client/purchases/mercadopago (callback)
- Status: 200 on success, 400 on error
- Structure: { purchase } or { message, error }
- Redirect handling for non-JSON requests

POST /agency/createAgreement  
- Status: 201 on success, 500 on error
- Structure: { message, agreement }
- Content-Type: application/json
```

#### **Test Case 9.2: HTTP Status Codes**
```
✅ Verify Correct Status Codes:
- 200: Successful callback processing
- 201: Successful resource creation
- 400: Bad request (missing payment_id, invalid data)
- 403: Forbidden (user not associated with agency)
- 422: Validation errors
- 500: Server errors (service exceptions)
```

---

## 🔧 Service-Specific Testing (LOW PRIORITY)

### 10. Individual Service Testing
#### **Test Case 10.1: SaleService Methods**
```
✅ Test Service Methods:
- validateSaleData() with various input scenarios
- createPlanSale() with complete workflow
- handleFileUpload() with different file types
- sendPlanInvitation() email sending
```

#### **Test Case 10.2: PaymentProcessingService Methods**
```
✅ Test Service Methods:
- validatePayment() with various payment statuses
- extractPaymentReference() with different reference formats
- createInvoiceFromPayment() with valid/invalid users
- validatePaymentReference() business rule validation
```

#### **Test Case 10.3: AgreementService Methods**
```
✅ Test Service Methods:
- validateAgreementData() with various scenarios
- createAgreement() complete workflow
- validateNoDuplicateAgreement() business rule
- getAgreementStats() data accuracy
```

---

## 🚦 Regression Testing Checklist

### 11. Existing Functionality Verification
```
✅ Core Features Still Working:
□ User authentication and login
□ Dashboard loading for all user roles
□ Product creation and management
□ Credit management system (recently added)
□ File upload functionality across the system
□ Email notification system
□ MercadoPago payment integration
□ Revenue distribution calculations
□ User role-based navigation
□ API endpoint accessibility
```

### 12. Performance Impact Assessment
```
✅ Performance Checks:
□ Page load times unchanged
□ API response times within acceptable limits
□ Database query performance not degraded
□ Memory usage patterns normal
□ No new N+1 query problems introduced
```

---

## 🛠️ Development Environment Testing

### 13. Local Development Setup
```
✅ Environment Verification:
□ Application starts without errors
□ All routes accessible
□ Database migrations run successfully
□ Seeders work correctly
□ Queue workers process jobs (if applicable)
□ Mail system configured properly
```

### 14. Error Handling & Logging
```
✅ Error Management:
□ Service exceptions properly logged
□ Controller error responses formatted correctly
□ Database errors handled gracefully
□ External service failures managed appropriately
□ User-friendly error messages displayed
```

---

## 📋 Testing Execution Plan

### **Phase 1: Critical Path (Day 1)**
1. Execute Test Cases 1.1-1.3 (Agency Sales)
2. Execute Test Cases 2.1-2.3 (MercadoPago Payments)
3. Execute Test Cases 3.1-3.2 (Agency Agreements)
4. Execute Test Case 9.1-9.2 (API Responses)

### **Phase 2: Integration (Day 2)**
1. Execute Test Cases 4.1-4.2 (Service Dependencies)
2. Execute Test Cases 5.1-6.1 (Email & File Integration)
3. Execute Test Cases 7.1-7.2 (Data Integrity)
4. Execute Test Cases 8.1-8.2 (Authentication)

### **Phase 3: Regression (Day 3)**
1. Execute Test Cases 11-12 (Existing Functionality)
2. Execute Test Cases 13-14 (Environment & Error Handling)
3. Execute Test Cases 10.1-10.3 (Service-Specific)

---

## 🎯 Success Criteria

### **All Tests Must Pass**:
- ✅ No HTTP 500 errors on refactored endpoints
- ✅ Database integrity maintained
- ✅ Email notifications working
- ✅ File uploads functioning
- ✅ Payment processing operational
- ✅ User authentication unchanged
- ✅ Response formats consistent
- ✅ Error handling improved

### **Acceptable Results**:
- ✅ Performance within 10% of previous benchmarks
- ✅ All existing features functional
- ✅ No data corruption or loss
- ✅ Error messages more descriptive than before

---

## 🚨 Rollback Plan

If critical issues are discovered:

1. **Immediate**: Revert to previous commit before refactoring
2. **Database**: Restore from backup if data corruption detected
3. **Analysis**: Identify specific service causing issues
4. **Incremental Fix**: Address service-by-service rather than full rollback
5. **Communication**: Notify stakeholders of any temporary service disruptions

---

## 📞 Test Execution Notes

**Tester Instructions**:
- Run tests in order of priority (Critical → Medium → Low)
- Document any failures with detailed error messages
- Note performance differences (better or worse)
- Check browser console for JavaScript errors
- Verify database records match expected results
- Test with different user roles and permissions

**Test Environment**:
- Use development/staging environment
- Ensure fresh database with proper seeders
- Configure mail catching (Mailtrap, MailHog, etc.)
- Enable debug mode for detailed error information
- Monitor logs during testing

This comprehensive testing plan ensures that the controller refactoring maintains system stability while improving code architecture.