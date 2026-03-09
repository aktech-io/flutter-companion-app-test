import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import { QrCode, X as XIcon, Plane, Calendar, Clock, Download } from "lucide-react";
import StatusBar from "@/components/StatusBar";
import BottomNav from "@/components/BottomNav";

type Tab = "upcoming" | "past" | "cancelled";

const MyBookings = () => {
  const navigate = useNavigate();
  const [tab, setTab] = useState<Tab>("upcoming");

  const tabs: { key: Tab; label: string }[] = [
    { key: "upcoming", label: "Upcoming" },
    { key: "past", label: "Past" },
    { key: "cancelled", label: "Cancelled" },
  ];

  return (
    <div className="h-full flex flex-col relative bg-background">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        <h2 className="font-display text-[22px] text-primary px-6 pb-3">My Bookings</h2>
        <div className="flex gap-2 px-6 pb-3">
          {tabs.map((t) => (
            <button
              key={t.key}
              onClick={() => setTab(t.key)}
              className={`flex-1 h-9 rounded-pill text-[13px] font-display btn-press transition-colors ${
                tab === t.key ? "bg-accent text-accent-foreground" : "border border-muted text-muted"
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>
      </div>

      <div className="flex-1 overflow-y-auto px-4 py-4 pb-24">
        {tab === "upcoming" && (
          <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
            <BookingCard
              status="confirmed"
              court="A-Airbus"
              date="Mon, 9 March 2026"
              time="5:00 PM – 6:00 PM"
              price="280 ETB"
              onView={() => navigate("/bookings/1")}
            />
            <BookingCard
              status="confirmed"
              court="B-Boeing"
              date="Wed, 11 March 2026"
              time="7:00 AM – 8:00 AM"
              price="200 ETB"
              onView={() => navigate("/bookings/2")}
            />
          </motion.div>
        )}
        {tab === "past" && (
          <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
            <BookingCard
              status="completed"
              court="C-Bombardier"
              date="Fri, 7 March 2026"
              time="4:00 PM – 5:00 PM"
              price="200 ETB"
            />
          </motion.div>
        )}
        {tab === "cancelled" && (
          <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
            <BookingCard
              status="cancelled"
              court="A-Airbus"
              date="Thu, 6 March 2026"
              time="6:00 PM – 7:00 PM"
              price="350 ETB"
              refund="140 ETB"
            />
          </motion.div>
        )}
      </div>

      <BottomNav />
    </div>
  );
};

const BookingCard = ({
  status,
  court,
  date,
  time,
  price,
  refund,
  onView,
}: {
  status: "confirmed" | "completed" | "cancelled";
  court: string;
  date: string;
  time: string;
  price: string;
  refund?: string;
  onView?: () => void;
}) => {
  const borderColor = status === "confirmed" ? "border-l-success" : status === "cancelled" ? "border-l-destructive" : "border-l-past";
  const chipColors = status === "confirmed" ? "bg-success/15 text-success" : status === "cancelled" ? "bg-destructive/15 text-destructive" : "bg-past/30 text-muted";
  const chipLabel = status === "confirmed" ? "Confirmed" : status === "cancelled" ? "Cancelled" : "Completed";

  return (
    <div className={`bg-card rounded-card shadow-card border-l-4 ${borderColor} p-4 mb-3`}>
      <div className="flex items-center justify-between mb-2">
        <div className="flex items-center gap-2">
          <Plane size={14} className="text-accent" />
          <span className="font-display text-[15px] text-primary">{court} Court</span>
        </div>
        <span className={`text-[11px] font-display px-2.5 py-0.5 rounded-pill ${chipColors}`}>{chipLabel}</span>
      </div>
      <div className="flex items-center gap-3 text-muted text-[12px] font-body mb-2">
        <span className="flex items-center gap-1"><Calendar size={12} /> {date}</span>
        <span className="flex items-center gap-1"><Clock size={12} /> {time}</span>
      </div>
      <div className="h-px bg-border my-2" />
      <div className="flex items-center justify-between">
        <span className={`font-display text-[15px] ${status === "completed" ? "text-muted" : "text-accent"}`}>{price}</span>
        <div className="flex gap-2">
          {status === "confirmed" && (
            <>
              <button onClick={onView} className="w-8 h-8 rounded-full bg-secondary/10 flex items-center justify-center btn-press">
                <QrCode size={14} className="text-secondary" />
              </button>
              <button className="w-8 h-8 rounded-full bg-destructive/10 flex items-center justify-center btn-press">
                <XIcon size={14} className="text-destructive" />
              </button>
            </>
          )}
          {status === "completed" && (
            <button className="text-secondary text-[12px] font-body flex items-center gap-1">
              <Download size={12} /> Receipt
            </button>
          )}
          {status === "cancelled" && refund && (
            <span className="text-success text-[12px] font-body">Refunded {refund}</span>
          )}
        </div>
      </div>
    </div>
  );
};

export default MyBookings;
