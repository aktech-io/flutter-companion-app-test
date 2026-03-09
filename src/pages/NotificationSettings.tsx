import { useState } from "react";
import { ArrowLeft } from "lucide-react";
import { useNavigate } from "react-router-dom";
import StatusBar from "@/components/StatusBar";

const sections = [
  {
    title: "Booking Updates",
    items: [
      { label: "Booking Confirmation", defaultOn: true },
      { label: "Booking Reminders", defaultOn: true },
      { label: "Cancellation Alerts", defaultOn: true },
    ],
  },
  {
    title: "Reminders — Advance Notice",
    items: [
      { label: "24 hours before", defaultOn: true },
      { label: "1 hour before", defaultOn: true },
      { label: "15 minutes before", defaultOn: false },
    ],
  },
  {
    title: "Channels",
    items: [
      { label: "Push Notifications", defaultOn: true },
      { label: "SMS Alerts", defaultOn: true },
      { label: "Email Notifications", defaultOn: true },
    ],
  },
  {
    title: "Club Updates",
    items: [
      { label: "ALPA Announcements", defaultOn: true },
      { label: "Court Status Alerts", defaultOn: false },
    ],
  },
];

const NotificationSettings = () => {
  const navigate = useNavigate();
  const [toggles, setToggles] = useState<Record<string, boolean>>(() => {
    const initial: Record<string, boolean> = {};
    sections.forEach((s) => s.items.forEach((item) => { initial[item.label] = item.defaultOn; }));
    return initial;
  });

  const toggle = (label: string) => setToggles((prev) => ({ ...prev, [label]: !prev[label] }));

  return (
    <div className="h-full flex flex-col bg-background overflow-y-auto">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        <div className="flex items-center gap-3 px-4 pb-3">
          <button onClick={() => navigate(-1)} className="btn-press"><ArrowLeft size={22} className="text-primary" /></button>
          <h2 className="font-display text-[22px] text-primary">Notifications</h2>
        </div>
      </div>

      <div className="px-4 py-4">
        {sections.map((section) => (
          <div key={section.title} className="mb-4">
            <p className="text-muted text-[11px] font-display uppercase tracking-wider mb-2 px-1">{section.title}</p>
            <div className="bg-card rounded-card shadow-card overflow-hidden">
              {section.items.map((item) => (
                <div key={item.label} className="flex items-center justify-between px-4 py-3.5 border-b border-border last:border-b-0">
                  <span className="text-[14px] font-body text-foreground">{item.label}</span>
                  <button
                    onClick={() => toggle(item.label)}
                    className={`w-[51px] h-[31px] rounded-full p-0.5 transition-colors ${
                      toggles[item.label] ? "bg-accent" : "bg-border"
                    }`}
                  >
                    <div
                      className={`w-[27px] h-[27px] rounded-full bg-card shadow-sm transition-transform ${
                        toggles[item.label] ? "translate-x-[20px]" : "translate-x-0"
                      }`}
                    />
                  </button>
                </div>
              ))}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

export default NotificationSettings;
