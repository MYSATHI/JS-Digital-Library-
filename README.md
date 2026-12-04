# J.S Digital Library — website starter

This folder contains a responsive front-end starter for J.S Digital Library.

## Included
- Responsive public homepage and library information
- 80-seat booking request interface
- Digital library resource categories and search
- Sample online quiz interaction
- Student/admin login entry point (integration placeholder)
- Contact links and mobile navigation

## Important status
This is a **front-end preview**, not yet a production multi-user library management system.
Booking requests currently use this browser's `localStorage`; they are not shared with the owner or other visitors. Login is a placeholder. No real admin authentication, cloud database, file storage, or live seat locking is enabled yet. Do not use this preview to accept real bookings or collect sensitive student data.

## Run locally
Open `index.html` in a modern browser.

## Free static hosting
You can deploy the folder to a static host such as Netlify or Cloudflare Pages. Upload the project folder or connect a Git repository. A free subdomain is generally provided, subject to the provider's current terms and limits.

## Production backend checklist
Recommended next step: connect Supabase (or an equivalent managed backend):
1. Create `profiles`, `seats`, `bookings`, `resources`, `tests`, `questions`, `attempts`, and `notices` tables.
2. Enable email/password authentication.
3. Use role-based access: `student` and `admin`.
4. Add Row Level Security policies. Students may read/update only their own profile and bookings; only admins can manage seats, resources, tests and notices.
5. Store PDFs in a private or access-controlled storage bucket and validate file types and sizes.
6. Implement server-side booking conflict checks / transactions so two users cannot reserve the same seat and time.
7. Never put a service-role secret in browser code. Keep privileged operations on a trusted server/edge function.
8. Set up backups, privacy notice, consent and data-retention rules.

## Supabase SQL starter
See `supabase-schema.sql`. Review and test policies before production use. Create the first admin securely through the Supabase dashboard and assign the admin role manually; never expose an admin signup option to the public.

## Owner details shown on site
J.S Digital Library
Subantha Mond, Karanul Pool, Shahabganj, Chandauli, Uttar Pradesh, India
+91 80903 70654 / +91 75189 64408
mr.sathi001@gmqil.com


## Library photo gallery
The `images/` folder contains the six real photos supplied for J.S Digital Library. The homepage Gallery section displays the building, entrance, reading spaces, approach road and bicycle parking. Keep the `images/` folder alongside `index.html` when uploading the site.
