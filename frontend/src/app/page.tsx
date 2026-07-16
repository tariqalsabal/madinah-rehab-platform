import Link from "next/link";
import { StatsBand } from "@/components/StatsBand";
import { Reveal } from "@/components/Reveal";
import {
  Users, Building2, GraduationCap, Briefcase, HandHeart,
  Search, FileCheck, Award, UserPlus, ArrowLeft,
} from "lucide-react";

// الصفحة الرئيسية — تصميم احترافي بهوية الجمعية
export default function HomePage() {
  const audiences = [
    { icon: Users, t: "المستفيدون", d: "أنشئ ملفك، ارفع سيرتك، وتقدّم على الفرص المناسبة لك.", href: "/register?type=BENEFICIARY" },
    { icon: Building2, t: "الشركات", d: "انشر وظائفك واستعرض المرشحين المؤهّلين عبر الجمعية.", href: "/register?type=COMPANY" },
    { icon: GraduationCap, t: "المعاهد", d: "أضف برامجك التدريبية وقدّم مقاعد ومنحاً مدعومة.", href: "/register?type=INSTITUTE" },
    { icon: HandHeart, t: "الجهات المانحة", d: "تبرّع بوظائف أو مقاعد تدريبية وتابع أثر عطائك.", href: "/register?type=DONOR" },
  ];
  const steps = [
    { icon: UserPlus, t: "سجّل وأنشئ ملفك", d: "حساب موحّد لكل الأطراف مع تحقّق واعتماد من الجمعية." },
    { icon: Search, t: "مطابقة ذكية", d: "محرك يحسب نسبة توافقك مع كل فرصة من 0 إلى 100%." },
    { icon: FileCheck, t: "تقديم ومتابعة", d: "قدّم على الوظائف والبرامج وتابع حالتك لحظياً." },
    { icon: Award, t: "توظيف وخطابات", d: "خطابات تعريف موثّقة برمز QR ومتابعة حتى التوظيف." },
  ];
  const donations = [
    { icon: Briefcase, t: "تبرع وظيفي", d: "شركة تتبرّع بعدد وظائف (مثال: 10 محاسب، 20 مبيعات).", href: "/donate?type=JOB" },
    { icon: GraduationCap, t: "تبرع تدريبي", d: "معهد يقدّم مقاعد مجانية أو خصماً 50%/100% أو منحة.", href: "/donate?type=TRAINING" },
    { icon: HandHeart, t: "تبرع توظيفي", d: "شركة توظيف توفّر فرصاً أو ترعى عملية التوظيف كاملة.", href: "/donate?type=RECRUITMENT" },
  ];

  return (
    <div className="space-y-16">
      {/* Hero — تدرّج أخضر تعلوه هالات ذهبية، ويختمه خيط «اللُّحمة الذهبية» */}
      <section className="brand-gradient relative overflow-hidden rounded-3xl p-10 text-center text-white shadow-brand-lg md:p-16">
        {/* هالات ضوئية ناعمة */}
        <div className="pointer-events-none absolute -left-16 -top-16 h-64 w-64 rounded-full bg-gold/25 blur-3xl" />
        <div className="pointer-events-none absolute -bottom-24 -right-12 h-64 w-64 rounded-full bg-leaf/25 blur-3xl" />
        <div className="pointer-events-none absolute left-1/2 top-0 h-40 w-[40rem] -translate-x-1/2 rounded-full bg-gold/10 blur-3xl" />
        {/* شبكة دقيقة تعطي عمقاً */}
        <div
          className="pointer-events-none absolute inset-0 opacity-[0.07]"
          style={{
            backgroundImage:
              "linear-gradient(rgba(255,255,255,.8) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,.8) 1px, transparent 1px)",
            backgroundSize: "44px 44px",
          }}
        />

        <span className="relative inline-flex items-center gap-2 rounded-full border border-gold/40 bg-white/10 px-4 py-1.5 text-sm backdrop-blur-sm">
          <span className="h-1.5 w-1.5 rounded-full bg-gold" />
          جمعية مستودع المدينة المنورة الخيري
        </span>

        <h1 className="relative mt-6 text-3xl font-bold leading-[1.25] tracking-tight md:text-5xl">
          نَصِلُ المستفيدين<br className="hidden md:block" />{" "}
          <span className="text-gold-light">بفرص العمل والتأهيل</span>
        </h1>

        {/* اللُّحمة الذهبية — خيط يصل طرفَي العنوان */}
        <span className="seam-gradient relative mx-auto mt-6 block h-[3px] w-28 rounded-full" />

        <p className="relative mx-auto mt-6 max-w-2xl leading-relaxed text-white/85 md:text-lg">
          نربط المستفيدين بالشركات والمعاهد وشركات التوظيف والجهات المانحة، عبر محرك مطابقة ذكي
          ونظام تبرعات وظيفية وتدريبية يصنع أثراً حقيقياً.
        </p>

        <div className="relative mt-9 flex flex-wrap justify-center gap-3">
          <Link href="/jobs" className="btn-gold flex items-center gap-2">تصفّح الوظائف <ArrowLeft size={18} /></Link>
          <Link href="/programs" className="btn-ghost">البرامج التدريبية</Link>
        </div>
      </section>

      {/* إحصائيات حيّة */}
      <StatsBand />

      {/* عن الجمعية */}
      <section className="rounded-3xl border bg-white p-8 md:p-10">
        <div className="grid items-center gap-8 md:grid-cols-2">
          <div>
            <span className="badge-gold">جمعية مسجّلة برقم 626</span>
            <h2 className="mt-3 text-2xl font-bold text-brand-dark">منصةٌ من قلب عملٍ خيريٍّ عريق</h2>
            <p className="mt-3 leading-8 text-muted-foreground">
              تُشغّل المنصة <b>جمعية مستودع المدينة المنورة الخيري</b>، الجمعية الخيرية غير الربحية التي
              أُنشئت عام 1415هـ وترعى الأسر المستفيدة وتغطي منطقة المدينة المنورة كاملة عبر 14 فرعاً —
              لتمتدّ خبرتها في خدمة الناس إلى تمكينهم مهنياً عبر التأهيل والتوظيف.
            </p>
            <Link href="/about" className="btn-primary mt-5 inline-block">تعرّف على الجمعية</Link>
          </div>
          <div className="grid grid-cols-3 gap-3">
            {[["14", "فرعاً"], ["+10,000", "أسرة"], ["30", "عاماً"]].map(([n, l]) => (
              <div key={l} className="rounded-2xl bg-brand-light p-4 text-center">
                <p className="text-2xl font-bold text-brand">{n}</p>
                <p className="text-xs text-brand-dark">{l}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* كيف تعمل المنصة */}
      <Reveal><section>
        <div className="mb-8 text-center">
          <h2 className="text-2xl font-bold text-brand-dark md:text-3xl">كيف تعمل المنصة؟</h2>
          <p className="mt-2 text-muted-foreground">أربع خطوات من التسجيل إلى التوظيف.</p>
        </div>
        <div className="grid gap-5 md:grid-cols-4">
          {steps.map((s, i) => (
            <div key={s.t} className="card-brand relative">
              <span className="absolute left-4 top-4 text-3xl font-bold text-brand-light">{i + 1}</span>
              <span className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand text-white">
                <s.icon size={24} />
              </span>
              <h3 className="mt-4 font-semibold text-brand-dark">{s.t}</h3>
              <p className="mt-1 text-sm text-muted-foreground">{s.d}</p>
            </div>
          ))}
        </div>
      </section></Reveal>

      {/* أنواع التبرعات */}
      <Reveal><section className="rounded-3xl bg-brand-light p-8 md:p-12">
        <div className="mb-8 text-center">
          <h2 className="text-2xl font-bold text-brand-dark md:text-3xl">مفهوم جديد للتبرّع</h2>
          <p className="mt-2 text-muted-foreground">عطاءٌ يصنع وظائف وفرص تدريب، لا مجرّد مبالغ.</p>
        </div>
        <div className="grid gap-5 md:grid-cols-3">
          {donations.map((d) => (
            <Link key={d.t} href={d.href} className="group rounded-xl border-t-4 border-t-gold bg-white p-6 shadow-sm transition hover:-translate-y-1 hover:shadow-md">
              <span className="flex h-12 w-12 items-center justify-center rounded-xl bg-gold-light text-gold-dark">
                <d.icon size={24} />
              </span>
              <h3 className="mt-4 font-semibold text-brand-dark">{d.t}</h3>
              <p className="mt-1 text-sm text-muted-foreground">{d.d}</p>
              <span className="mt-3 inline-block text-sm font-medium text-gold-dark transition group-hover:translate-x-1">تبرّع الآن ←</span>
            </Link>
          ))}
        </div>
        <div className="mt-6 text-center">
          <Link href="/donate" className="btn-gold">تعرّف على أنواع التبرّع</Link>
        </div>
      </section></Reveal>

      {/* الجمهور المستهدف */}
      <Reveal><section>
        <div className="mb-8 text-center">
          <h2 className="text-2xl font-bold text-brand-dark md:text-3xl">انضمّ إلى المنصة</h2>
          <p className="mt-2 text-muted-foreground">اختر دورك وابدأ الآن.</p>
        </div>
        <div className="grid gap-5 md:grid-cols-4">
          {audiences.map((a) => (
            <Link key={a.t} href={a.href} className="card-brand group hover:-translate-y-1 hover:shadow-md">
              <span className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-light text-brand transition group-hover:bg-brand group-hover:text-white">
                <a.icon size={24} />
              </span>
              <h3 className="mt-4 text-lg font-semibold text-brand-dark">{a.t}</h3>
              <p className="mt-1 text-sm text-muted-foreground">{a.d}</p>
            </Link>
          ))}
        </div>
      </section></Reveal>

      {/* CTA */}
      <Reveal><section className="brand-gradient flex flex-col items-center gap-4 rounded-3xl p-10 text-center text-white">
        <h2 className="text-2xl font-bold md:text-3xl">جاهز لتبدأ رحلتك؟</h2>
        <p className="max-w-xl text-white/85">سجّل اليوم وكن جزءاً من منظومة تأهيل وتوظيف موثوقة في المدينة المنورة.</p>
        <Link href="/register" className="btn-gold mt-2">إنشاء حساب مجاني</Link>
      </section></Reveal>
    </div>
  );
}
