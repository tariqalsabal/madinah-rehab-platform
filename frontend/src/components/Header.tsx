"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { useSession, signOut } from "next-auth/react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Menu, X, LogOut, LayoutDashboard, Bell, MessageCircle } from "lucide-react";
import { NotificationsApi, MessagesApi } from "@/lib/api";

const NAV = [
  { h: "/jobs", t: "الوظائف" },
  { h: "/programs", t: "البرامج" },
  { h: "/companies", t: "الشركاء" },
  { h: "/donate", t: "تبرّع" },
  { h: "/about", t: "عن الجمعية" },
  { h: "/success-stories", t: "قصص نجاح" },
  { h: "/faq", t: "الأسئلة" },
  { h: "/contact", t: "تواصل بنا" },
];

export function Header() {
  const { data: session, status } = useSession();
  const [open, setOpen] = useState(false);
  const [bellOpen, setBellOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const qc = useQueryClient();

  // النافبار يتقلّص عند التمرير
  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 10);
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);
  const name = (session?.user?.name as string) || "";
  const uid = Number((session as any)?.userId);
  const authed = status === "authenticated" && uid > 0;

  const notifs = useQuery({ queryKey: ["notifs", uid], queryFn: () => NotificationsApi.list(uid), enabled: authed, refetchInterval: 20000 });
  const convos = useQuery({ queryKey: ["convos-hdr", uid], queryFn: () => MessagesApi.conversations(uid), enabled: authed, refetchInterval: 20000 });
  const unreadN = notifs.data?.filter((n: any) => n.is_read === "N").length || 0;
  const unreadM = convos.data?.reduce((s: number, c: any) => s + Number(c.unread || 0), 0) || 0;

  return (
    <header className={`fixed inset-x-0 top-0 z-50 px-4 transition-all duration-300 ${scrolled ? "pt-2" : "pt-4"}`}>
      <div className={`glass container mx-auto flex items-center justify-between rounded-2xl px-5 transition-all duration-300 ${scrolled ? "h-16" : "h-[72px]"}`}>
        <Link href="/" className="flex items-center gap-3">
          <span className="flex h-11 w-11 items-center justify-center overflow-hidden rounded-full bg-white shadow-brand ring-1 ring-gold/30">
            <img src="/logo.png" alt="شعار الجمعية" className="h-10 w-10 object-contain" />
          </span>
          <span className="divider-fade hidden h-8 w-px sm:block" />
          <span className="leading-tight">
            <span className="block text-xl font-bold tracking-wide text-brand-dark">وَصل</span>
            <span className="block text-[10px] font-medium text-muted-foreground">منصة التأهيل والتوظيف · مستودع المدينة المنورة</span>
          </span>
        </Link>

        <nav className="hidden gap-1 text-[13px] font-medium xl:flex">
          {NAV.map((n) => (
            <Link key={n.h} href={n.h} className="nav-link whitespace-nowrap rounded-lg px-3 py-2 text-brand-dark hover:bg-brand-light/60">
              {n.t}
            </Link>
          ))}
        </nav>

        <div className="flex items-center gap-3 text-brand-dark">
          {authed ? (
            <>
              <Link href="/messages" className="relative hidden sm:block" aria-label="الرسائل">
                <MessageCircle size={22} />
                {unreadM > 0 && <span className="absolute -right-2 -top-2 rounded-full bg-gold px-1.5 text-[10px] font-bold text-brand-dark">{unreadM}</span>}
              </Link>
              <div className="relative hidden sm:block">
                <button onClick={() => setBellOpen((o) => !o)} aria-label="الإشعارات"><Bell size={22} />
                  {unreadN > 0 && <span className="absolute -right-2 -top-2 rounded-full bg-gold px-1.5 text-[10px] font-bold text-brand-dark">{unreadN}</span>}
                </button>
                {bellOpen && (
                  <div className="absolute left-0 top-9 z-50 w-72 rounded-xl bg-white p-2 text-foreground shadow-xl">
                    <div className="mb-1 flex items-center justify-between px-2 text-xs">
                      <span className="font-semibold text-brand-dark">الإشعارات</span>
                      <button onClick={() => { NotificationsApi.read(uid).then(() => qc.invalidateQueries({ queryKey: ["notifs", uid] })); }} className="text-brand">تعليم الكل مقروء</button>
                    </div>
                    <div className="max-h-80 overflow-y-auto">
                      {!notifs.data?.length ? <p className="p-3 text-center text-xs text-muted-foreground">لا إشعارات</p> :
                        notifs.data.slice(0, 12).map((n: any) => (
                          <Link key={n.notif_id} href={n.link || "#"} onClick={() => setBellOpen(false)}
                            className={`block rounded-lg p-2 text-xs hover:bg-muted ${n.is_read === "N" ? "bg-brand-light/50" : ""}`}>
                            <span className="block font-medium text-brand-dark">{n.title}</span>
                            <span className="block text-muted-foreground">{n.body}</span>
                            <span className="block text-[10px] text-muted-foreground">{n.created_at}</span>
                          </Link>
                        ))}
                    </div>
                  </div>
                )}
              </div>
              <Link href="/dashboard" className="hidden items-center gap-1.5 rounded-lg px-2 py-1.5 text-sm transition-colors duration-300 hover:bg-brand-light/60 hover:text-brand sm:flex">
                <LayoutDashboard size={16} /> {name?.split("@")[0] || "حسابي"}
              </Link>
              <button onClick={() => signOut({ callbackUrl: "/" })} className="hidden items-center gap-1.5 rounded-lg border border-border bg-white px-3 py-1.5 text-sm transition-all duration-300 hover:border-gold/60 hover:bg-gold-light active:scale-95 sm:flex">
                <LogOut size={16} /> خروج
              </button>
            </>
          ) : (
            <Link href="/login" className="btn-gold text-sm">دخول</Link>
          )}
          <button onClick={() => setOpen((o) => !o)} className="xl:hidden" aria-label="القائمة">{open ? <X /> : <Menu />}</button>
        </div>
      </div>

      {open && (
        <nav className="glass container mx-auto mt-2 flex flex-col gap-1 rounded-2xl p-3 text-sm text-brand-dark xl:hidden">
          {NAV.map((n) => <Link key={n.h} href={n.h} onClick={() => setOpen(false)} className="rounded-lg px-3 py-2.5 transition-colors duration-300 hover:bg-brand-light/70">{n.t}</Link>)}
          {authed && <span className="seam-gradient my-1 h-px w-full opacity-30" />}
          {authed && <Link href="/dashboard" onClick={() => setOpen(false)} className="rounded-lg px-3 py-2.5 transition-colors duration-300 hover:bg-brand-light/70">لوحة التحكم</Link>}
          {authed && <Link href="/profile" onClick={() => setOpen(false)} className="rounded-lg px-3 py-2.5 transition-colors duration-300 hover:bg-brand-light/70">ملفي</Link>}
          {authed && <Link href="/messages" onClick={() => setOpen(false)} className="rounded-lg px-3 py-2.5 transition-colors duration-300 hover:bg-brand-light/70">الرسائل {unreadM > 0 ? `(${unreadM})` : ""}</Link>}
          {authed
            ? <button onClick={() => signOut({ callbackUrl: "/" })} className="rounded-lg px-3 py-2.5 text-right transition-colors duration-300 hover:bg-gold-light">خروج</button>
            : <Link href="/login" onClick={() => setOpen(false)} className="rounded-lg px-3 py-2.5 transition-colors duration-300 hover:bg-gold-light">دخول</Link>}
        </nav>
      )}
    </header>
  );
}
