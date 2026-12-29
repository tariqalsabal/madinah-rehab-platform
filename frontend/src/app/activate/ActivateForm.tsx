"use client";

import { signIn } from "next-auth/react";
import { useSearchParams } from "next/navigation";
import { useEffect, useState } from "react";
import Link from "next/link";
import axios from "axios";
import { Mail, Lock, ShieldCheck } from "lucide-react";

// تفعيل الحساب: المستفيد يضع كلمة مرور بنفسه عبر رابط الدعوة (رمز عشوائي لمرة واحدة).
// لا تُعرض بيانات شخصية قبل التفعيل؛ كلمة المرور لا تُخزَّن ولا تُسجَّل في أي مكان خارج طلب التفعيل نفسه.
const base = process.env.NEXT_PUBLIC_API_BASE || "/api/backend";

type Info = { valid: boolean; needs_email: boolean };

export default function ActivateForm() {
  const token = (useSearchParams().get("t") || "").trim();
  const [info, setInfo] = useState<Info | null>(null);
  const [loadErr, setLoadErr] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [confirm, setConfirm] = useState("");
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState<{ email: string; signedIn: boolean } | null>(null);

  useEffect(() => {
    if (!token) { setInfo({ valid: false, needs_email: false }); return; }
    axios.post(`${base}/auth/activation-info`, { token })
      .then((r) => setInfo({ valid: !!r.data?.valid, needs_email: !!r.data?.needs_email }))
      .catch(() => setLoadErr("تعذّر التحقق من الرابط الآن. أعد المحاولة بعد قليل."));
  }, [token]);

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setErr("");
    if (password.length < 8 || !/[A-Za-z\u0600-\u06FF]/.test(password) || !/[0-9\u0660-\u0669]/.test(password))
      return setErr("كلمة المرور ٨ خانات على الأقل وتحوي حروفًا وأرقامًا.");
    if (password !== confirm) return setErr("كلمتا المرور غير متطابقتين.");
    setBusy(true);
    try {
      const { data } = await axios.post(`${base}/auth/activate`, { token, password, email: info?.needs_email ? email.trim() : undefined });
      const login = String(data?.email || email);
      // دخول مباشر بعد التفعيل؛ إن تعذّر يُحوَّل المستخدم إلى شاشة الدخول
      const res = await signIn("credentials", { email: login, password, redirect: false });
      setDone({ email: login, signedIn: !res?.error });
      if (!res?.error) window.location.href = "/dashboard";
    } catch (ex: any) {
      setErr(ex?.response?.data?.message || "تعذّر إكمال التفعيل. أعد المحاولة.");
    } finally {
      setBusy(false);
      setPassword(""); setConfirm("");
    }
  }

  const shell = (inner: React.ReactNode) => (
    <div className="mx-auto max-w-md rounded-3xl border bg-white p-8 shadow-sm md:p-10">{inner}</div>
  );

  if (loadErr) return shell(<p className="text-center text-red-600">{loadErr}</p>);
  if (!info) return shell(<p className="text-center text-muted-foreground">جارٍ التحقق من الرابط…</p>);
  if (done) {
    return shell(
      <div className="space-y-3 text-center">
        <ShieldCheck className="mx-auto text-brand" size={36} />
        <h1 className="text-xl font-bold text-brand-dark">تم تفعيل حسابك</h1>
        <p className="text-sm text-muted-foreground">اسم الدخول: <bdi dir="ltr">{done.email}</bdi></p>
        {!done.signedIn && <Link href="/login" className="btn-primary inline-block">تسجيل الدخول</Link>}
      </div>
    );
  }
  if (!info.valid) {
    return shell(
      <div className="space-y-3 text-center">
        <h1 className="text-xl font-bold text-brand-dark">الرابط غير صالح</h1>
        <p className="text-sm text-muted-foreground">انتهت صلاحية الرابط أو سبق استعماله. اطلب رابطًا جديدًا من الجمعية، أو سجّل الدخول إن كان حسابك مفعّلًا.</p>
        <Link href="/login" className="btn-primary inline-block">تسجيل الدخول</Link>
      </div>
    );
  }

  return shell(
    <>
      <h1 className="mb-1 text-center text-2xl font-bold text-brand-dark">تفعيل الحساب</h1>
      <p className="mb-6 text-center text-sm text-muted-foreground">أنشأت لك الجمعية حسابًا في منصة وصل. اختر كلمة مرور خاصة بك لتفعيله.</p>
      <form onSubmit={onSubmit} className="space-y-4">
        {info.needs_email && (
          <div className="flex items-center gap-2 rounded-lg border px-3 focus-within:border-brand">
            <Mail size={18} className="text-muted-foreground" />
            <input type="email" required placeholder="بريدك الإلكتروني (اسم الدخول)" value={email} autoComplete="email"
              onChange={(e) => setEmail(e.target.value)} className="w-full bg-transparent py-2.5 outline-none" />
          </div>
        )}
        <div className="flex items-center gap-2 rounded-lg border px-3 focus-within:border-brand">
          <Lock size={18} className="text-muted-foreground" />
          <input type="password" required minLength={8} placeholder="كلمة المرور (٨ خانات على الأقل بحروف وأرقام)" value={password} autoComplete="new-password"
            onChange={(e) => setPassword(e.target.value)} className="w-full bg-transparent py-2.5 outline-none" />
        </div>
        <div className="flex items-center gap-2 rounded-lg border px-3 focus-within:border-brand">
          <Lock size={18} className="text-muted-foreground" />
          <input type="password" required minLength={8} placeholder="تأكيد كلمة المرور" value={confirm} autoComplete="new-password"
            onChange={(e) => setConfirm(e.target.value)} className="w-full bg-transparent py-2.5 outline-none" />
        </div>
        {err && <p className="text-sm text-red-600">{err}</p>}
        <button type="submit" disabled={busy} className="btn-primary w-full disabled:opacity-60">
          {busy ? "جارٍ التفعيل…" : "تفعيل الحساب"}
        </button>
      </form>
    </>
  );
}
