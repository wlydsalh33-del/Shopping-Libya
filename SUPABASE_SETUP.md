# إعداد ربط SHOPPING LIBYA مع Supabase

## 1) إنشاء مشروع Supabase
أنشئ مشروعاً جديداً من https://supabase.com/dashboard إن لم يكن لديك مشروع جاهز.

## 2) تجهيز قاعدة البيانات
من مشروع Supabase افتح SQL Editor وشغّل بالترتيب:
1. محتوى `supabase/schema.sql`
2. محتوى `supabase/migrations/002_place_order.sql`

## 3) مفاتيح التطبيق
من Project Settings > API انسخ:
- Project URL
- anon / publishable key

لا تشارك أبداً `service_role` أو secret key، ولا تضعه داخل تطبيق الهاتف.

## 4) بناء Android
بعد إضافة القيم كأسرار آمنة في بيئة البناء:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

يجب تمريرهما إلى Flutter عبر `--dart-define`. لا يوجد اتصال فعلي قبل وضع القيم الصحيحة وتشغيل SQL.

## الحالة
المستودع يحتوي إعداد Supabase ومخطط الجداول. هذا التغيير يضيف إجراءً آمناً لإنشاء الطلبات وحساب السعر من قاعدة البيانات. ما زال يلزم إعداد مشروع Supabase ومفاتيحه، ثم ربط شاشات التطبيق واختبارها قبل إصدار APK تشغيلي.
