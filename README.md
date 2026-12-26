# ObsidianAuth

ObsidianAuth is a role-based identity, access control, workflow, secure file-management, subscription, and analytics platform built with Express, MongoDB, and a static frontend served directly by the backend.

The project now includes a production-ready AWS S3 storage layer for:

- Secure image uploads
- PDF and document uploads
- Multiple file uploads
- File replacement with old-asset cleanup
- User profile image uploads
- Drag-and-drop uploads with previews and progress UI

## Stack Detection

- Frontend: static HTML, CSS, and vanilla JavaScript in `public/`
- Backend: Node.js + Express in `backend/`
- Database: MongoDB via Mongoose
- Authentication: JWT in HTTP-only cookies
- File storage: AWS S3 for new uploads, legacy local `uploads/` compatibility for existing records

## Highlights

- Role-based access for `admin`, `manager`, and `user`
- JWT auth, CSRF protection, request sanitization, and rate limiting
- Secure S3-backed upload pipeline with MIME, extension, and buffer validation
- Threat-aware upload screening with alert history and scoped review dashboards
- Organized S3 key structure under `users/`, `documents/`, `projects/`, and `products/`
- Multiple-file upload support with progress bars and drag-and-drop UI
- Image preview support before upload and secure preview routes after upload
- Profile image upload and removal from the protected shell
- File replacement support with automatic cleanup of replaced assets
- Manual UPI and QR subscription payments with admin approval workflow
- Real-time admin analytics dashboards powered by MongoDB aggregations
- Backward-compatible download/delete support for older locally stored files

## Project Structure

```text
.
|-- backend/
|   |-- config/
|   |   |-- db.js
|   |   |-- s3.js
|   |   `-- upload.js
|   |-- constants/
|   |   `-- upload.js
|   |-- controllers/
|   |   |-- authController.js
|   |   `-- fileController.js
|   |-- middleware/
|   |   `-- errorHandler.js
|   |-- models/
|   |   `-- schemas/
|   |       `-- profileImageSchema.js
|   |-- routes/
|   |-- services/
|   |   |-- storageService.js
|   |   `-- uploadService.js
|   |-- utils/
|   |   |-- accountSerializer.js
|   |   |-- appError.js
|   |   `-- uploadUtils.js
|   |-- .env.example
|   `-- server.js
|-- public/
|   |-- admin/
|   |-- manager/
|   |-- user/
|   |-- css/
|   `-- js/
|       `-- upload.js
`-- uploads/
```

## AWS S3 Integration Overview

New uploads are stored in S3 with unique names and bucket keys such as:

- `documents/user/<userId>/<year>/<month>/<file>`
- `projects/manager/<userId>/<year>/<month>/<file>`
- `users/<userId>/profile/<file>`

The application keeps the existing database-driven file permissions. Users still download and preview files through the app's authenticated routes, while the actual file bytes are streamed from S3 behind the scenes.

This means:

- Existing route behavior stays intact
- Buckets can remain private
- Frontend code does not need direct AWS credentials
- Older local files continue to work until replaced or deleted

## Installation

### 1. Install dependencies

```powershell
cd backend
npm install
```

### 2. Configure environment variables

Copy `backend/.env.example` to `backend/.env` and fill in the values.

```powershell
Copy-Item .env.example .env
```

### 3. Start the application

Development:

```powershell
cd backend
npm run dev
```

Production-style start:

```powershell
cd backend
npm start
```

Open the app at `http://localhost:5000/` unless the configured port is different. In development, automatic port fallback is still supported when enabled.

## Required Environment Variables

These are required for S3 uploads to work:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_REGION`
- `AWS_BUCKET_NAME`

Core application variables are still required as well:

- `MONGO_URI`
- `JWT_SECRET`
- `JWT_EXPIRE`
- `FRONTEND_URL`
- `CORS_ORIGINS`

Mail and account recovery variables:

- `SMTP_HOST`
- `SMTP_PORT`
- `SMTP_EMAIL`
- `SMTP_PASSWORD`
- `EMAIL_FROM`

Manual payment variables:

- `PAYMENT_UPI_ID`
- `PAYMENT_UPI_NAME`
- `PAYMENT_QR_IMAGE_URL`
- `PAYMENT_SUPPORT_EMAIL`

Optional upload-related variables:

- `UPLOAD_MAX_FILE_SIZE_MB`
- `PROFILE_IMAGE_MAX_FILE_SIZE_MB`
- `MAX_FILES_PER_UPLOAD`
- `AWS_PUBLIC_BASE_URL`
- `AWS_CLOUDFRONT_URL`
- `CLAMAV_FAIL_CLOSED`

## AWS S3 Setup

### Bucket

Create a bucket in your target AWS region and keep it private for the default app flow.

### IAM permissions

The IAM user or role used by the app should have access to:

- `s3:PutObject`
- `s3:GetObject`
- `s3:DeleteObject`

Grant those permissions on:

- `arn:aws:s3:::YOUR_BUCKET_NAME/*`

### Notes

- Bucket CORS is not required for the default implementation because uploads pass through the backend.
- If you later expose files through CloudFront or a custom public base URL, set `AWS_CLOUDFRONT_URL` or `AWS_PUBLIC_BASE_URL`.

## Upload Features Included

- Single and multiple uploads
- Profile image uploads
- File replacement
- File delete support
- Image preview routes
- Drag-and-drop file selection
- Progress bar UI
- Upload retry for transient browser-side failures
- Validation for:
  - file size
  - file extension
  - MIME type
  - suspicious executable or HTML payloads

## API Surface

### File routes

- `POST /api/files`
- `PATCH /api/files/:id`
- `DELETE /api/files/:id`
- `GET /api/files/:id/download`
- `GET /api/files/:id/preview`
- `GET /api/files`
- `GET /api/files/my-files`
- `GET /api/files/others-files`
- `GET /api/files/counts`

### Subscription and payment routes

- `GET /api/subscriptions/plans`
- `GET /api/subscriptions/current`
- `POST /api/subscriptions/payments`
- `GET /api/subscriptions/payments/history`
- `GET /api/subscriptions/payments/:paymentId/status`
- `GET /api/subscriptions/payment-page`

### Admin payment and analytics routes

- `GET /api/admin/payments`
- `PATCH /api/admin/payments/:paymentId/approve`
- `PATCH /api/admin/payments/:paymentId/reject`
- `GET /api/admin/analytics/dashboard`
- `GET /api/admin/analytics/system-performance`
- `GET /api/admin/analytics/user-distribution`
- `GET /api/admin/analytics/login-activity`
- `GET /api/admin/analytics/task-status`
- `GET /api/admin/analytics/file-uploads`
- `GET /api/admin/analytics/login-attempts`
- `GET /api/admin/analytics/user-growth`
- `GET /api/admin/analytics/device-activity`
- `GET /api/admin/analytics/security-alerts`

### Profile image routes

- `POST /api/auth/profile-image`
- `DELETE /api/auth/profile-image`
- `GET /api/auth/profile-image`

## Frontend Behavior

Protected pages now support:

- drag-and-drop uploads
- multiple file selection
- upload progress indicators
- image previews before upload
- secure preview buttons for uploaded previewable files
- replace-file actions
- profile image upload and removal from the sidebar
- role-aware payment flow at `/payment` with QR and UPI app support
- live admin analytics at `/admin/analytics.html`

## Security Notes

- AWS credentials are read only from environment variables
- New uploads use `multer` memory storage and are validated before S3 upload
- Unsupported extensions and MIME types are rejected
- Suspicious executable, shell, and HTML payloads are blocked
- Admin-only approval gates protect payment activation and analytics access
- Duplicate payment identifiers and replay-style manual approvals are rejected
- S3 object names are unique and sanitized
- Existing role-based access control still governs every download and preview

## Testing Checklist

### Backend

1. Set valid MongoDB and AWS credentials in `backend/.env`.
2. Start the server with `npm run dev`.
3. Confirm `GET /health` returns `success: true`.
4. Log in as `admin`, `manager`, and `user`.

### File uploads

1. Open a files page for any role.
2. Drag one image into the uploader and confirm:
   - preview appears
   - progress bar advances
   - file is listed after upload
3. Upload multiple files together and confirm all records are created.
4. Open `Preview` on an image or PDF.
5. Use `Replace` on an existing file and confirm the file record updates.
6. Delete a file and confirm it is removed from the UI.

### Payments and subscriptions

1. Open the dashboard as `admin`, `manager`, or `user`.
2. Start an upgrade flow and confirm the app redirects to `/payment`.
3. Scan the QR or launch a UPI app and submit a UTR or transaction ID.
4. Confirm the payment appears in the admin review panel with `pending` status.
5. Approve the payment as an admin and confirm the user's plan, storage, and expiry update.
6. Confirm the dashboard refreshes and the upgrade email is delivered.

### System analytics

1. Log in as an admin and open `/admin/analytics.html`.
2. Confirm the charts load from live MongoDB data instead of placeholder values.
3. Confirm managers and users receive `403` for analytics APIs.
4. Leave the page open and confirm the performance cards auto-refresh.

### Profile image

1. Upload a profile image from any protected page sidebar.
2. Refresh the page and confirm the avatar persists.
3. Remove the profile image and confirm the initials fallback returns.

## Development Notes

- `uploads/` is still kept for compatibility with older local file records.
- New uploads are stored in S3.
- The backend currently has no automated test script, so verification is done through syntax checks and application smoke tests.

## License

This project does not currently declare a license.
