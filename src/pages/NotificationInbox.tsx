import { useState } from "react";
import { ArrowLeft } from "lucide-react";
import { useNavigate } from "react-router-dom";
import StatusBar from "@/components/StatusBar";

const notifications = [
  { type: "booking", title: "Booking Confirmed", body: "A-Airbus Court · 5:00 PM today", time: "2m ago", unread: true },
  { type: "payment", title: "Payment Received", body: "280 ETB via Telebirr", time: "3m ago", unread: true },
  { type: "club", title: "Court C Closed", body: "Court C-Bombardier will be unavailable 15–17 March for resurfacing.", time: "1h ago", unread: false },
  { type: "booking", title: "Reminder", body: "Your booking starts in 1 hour", time: "2h ago", unread: false },
];

const typeColors: Record<string, string> = {
  booking: "bg-accent",
  payment: "bg-success",
  club: "bg-secondary",
};

const filterTabs = ["All", "Bookings", "Payments", "Club"];

const NotificationInbox = () => {
  const navigate = useNavigate();
  const [filter, setFilter] = useState("All");

  const filtered = filter === "All" ? notifications : notifications.filter((n) =>
    filter === "Bookings" ? n.type === "booking" : filter === "Payments" ? n.type === "payment" : n.type === "club"
  );

  return (
    <div className="h-full flex flex-col bg-background overflow-y-auto">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        <div className="flex items-center justify-between px-4 pb-2">
          <div className="flex items-center gap-3">
            <button onClick={() => navigate(-1)} className="btn-press"><ArrowLeft size={22} className="text-primary" /></button>
            <h2 className="font-display text-[22px] text-primary">Notifications</h2>
          </div>
          <button className="text-secondary text-[13px] font-body">Mark all read</button>
        </div>
        <div className="flex gap-2 px-4 pb-3">
          {filterTabs.map((t) => (
            <button
              key={t}
              onClick={() => setFilter(t)}
              className={`px-3 py-1.5 rounded-pill text-[12px] font-display btn-press transition-colors ${
                filter === t ? "bg-accent text-accent-foreground" : "border border-muted text-muted"
              }`}
            >
              {t}
            </button>
          ))}
        </div>
      </div>

      <div className="px-4 py-3">
        {filtered.map((n, i) => (
          <div
            key={i}
            className={`bg-card rounded-card shadow-card p-4 mb-3 flex gap-3 ${
              n.unread ? "border-l-[3px] border-l-accent bg-[hsl(37,79%,52%,0.04)]" : ""
            }`}
          >
            <div className={`w-10 h-10 rounded-full ${typeColors[n.type]} flex items-center justify-center flex-shrink-0`}>
              <span className="text-[16px]">
                {n.type === "booking" ? "🎾" : n.type === "payment" ? "💳" : "📢"}
              </span>
            </div>
            <div className="flex-1 min-w-0">
              <div className="flex items-start justify-between">
                <p className={`text-[14px] font-body ${n.unread ? "font-bold text-primary" : "text-muted"}`}>{n.title}</p>
                <span className="text-muted text-[11px] font-body flex-shrink-0 ml-2">{n.time}</span>
              </div>
              <p className={`text-[13px] font-body mt-0.5 ${n.unread ? "text-foreground" : "text-muted"}`}>{n.body}</p>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

export default NotificationInbox;
