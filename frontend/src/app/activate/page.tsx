import type { Metadata } from "next";
import { Suspense } from "react";
import ActivateForm from "./ActivateForm";

// صفحة تفعيل الحساب برابط الدعوة (جسر أرومة ⇄ وصل). الرابط يحمل رمزًا لمرة واحدة؛ لا فهرسة ولا إرسال مرجع (Referer).
export const metadata: Metadata = {
  title: "تفعيل الحساب",
  robots: { index: false, follow: false },
  referrer: "no-referrer",
};

export default function ActivatePage() {
  return (
    <Suspense fallback={<p className="py-16 text-center text-muted-foreground">جارٍ التحميل…</p>}>
      <ActivateForm />
    </Suspense>
  );
}
