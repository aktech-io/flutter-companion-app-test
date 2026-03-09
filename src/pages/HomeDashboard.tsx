import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import { Bell, Calendar, Clock, MapPin, Trophy, Timer, Wallet, ChevronRight, Plane } from "lucide-react";
import StatusBar from "@/components/StatusBar";
import BottomNav from "@/components/BottomNav";

const quickSlots = [
  { court: "A-Airbus", time: "5:00 PM", price: "350 ETB" },
  { court: "B-Boeing", time: "6:00 PM", price: "350 ETB" },
  { court: "C-Bombardier", time: "5:00 PM", price: "200 ETB" },
];

const HomeDashboard = () => {
  const navigate = useNavigate();

  return (
    <div className="h-full flex flex-col relative">
      {/* Header gradient */}
      <div className="bg-gradient-to-br from-primary to-[hsl(211,53%,30%)] px-6 pb-6 flex-shrink-0">
        <StatusBar light />
        <div className="flex items-center justify-between mb-4">
          <div>
            <p className="text-primary-foreground/70 text-[14px] font-body">Good afternoon, ✈️</p>
            <h1 className="text-primary-foreground font-display text-[22px]">Capt. Tesfaye</h1>
          </div>
          <button onClick={() => navigate("/notifications")} className="relative btn-press">
            <Bell size={24} className="text-primary-foreground" />
            <div className="absolute -top-1 -right-1 w-3 h-3 bg-accent rounded-full border-2 border-primary" />
          </button>
        </div>
      </div>

      {/* Scrollable content */}
      <div className="flex-1 overflow-y-auto pb-24 -mt-3 relative z-10">
        {/* Upcoming booking */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="mx-4 bg-card rounded-card shadow-card border-l-4 border-l-accent p-4 mb-4"
        >
          <p className="text-secondary text-[11px] font-body uppercase tracking-widest mb-2">Your Next Booking</p>
          <div className="flex items-center gap-2 mb-2">
            <Plane size={16} className="text-accent" />
            <h3 className="font-display text-[18px] text-primary">A-Airbus Court</h3>
          </div>
          <div className="flex items-center gap-4 text-muted text-[13px] font-body mb-3">
            <span className="flex items-center gap-1"><Calendar size={14} /> Today, Mon 9 March</span>
            <span className="flex items-center gap-1"><Clock size={14} /> 5:00 – 6:00 PM</span>
          </div>
          <div className="flex items-center justify-between">
            <span className="bg-accent/15 text-accent text-[12px] font-display px-3 py-1 rounded-pill">
              Starts in 3h 45m
            </span>
            <div className="flex gap-2">
              <button className="text-[12px] text-secondary border border-secondary rounded-btn px-3 py-1.5 btn-press font-body">
                View Details
              </button>
              <button className="text-[12px] text-secondary border border-secondary rounded-btn px-3 py-1.5 btn-press font-body">
                <MapPin size={12} />
              </button>
            </div>
          </div>
        </motion.div>

        {/* Quick book */}
        <div className="px-4 mb-4">
          <div className="flex items-center justify-between mb-3">
            <h3 className="font-display text-[16px] text-primary">Available Now</h3>
            <button onClick={() => navigate("/calendar")} className="text-secondary text-[13px] font-body flex items-center gap-1">
              See all <ChevronRight size={14} />
            </button>
          </div>
          <div className="flex gap-3 overflow-x-auto pb-1 -mx-4 px-4">
            {quickSlots.map((slot, i) => (
              <motion.button
                key={i}
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: i * 0.1 }}
                onClick={() => navigate("/calendar")}
                className="min-w-[140px] bg-card rounded-card shadow-card p-3 text-left btn-press border border-border"
              >
                <p className="font-display text-[13px] text-primary mb-1">{slot.court}</p>
                <p className="text-muted text-[12px] font-body">{slot.time}</p>
                <div className="flex items-center justify-between mt-2">
                  <span className="text-accent font-display text-[13px]">{slot.price}</span>
                  <span className="flex items-center gap-1 text-success text-[11px] font-body">
                    <div className="w-1.5 h-1.5 rounded-full bg-success" /> Free
                  </span>
                </div>
              </motion.button>
            ))}
          </div>
        </div>

        {/* Stats */}
        <div className="grid grid-cols-3 gap-3 px-4 mb-4">
          {[
            { icon: "🎾", value: "12", label: "Sessions" },
            { icon: "⏱", value: "18h", label: "Played" },
            { icon: "💰", value: "3,600", label: "ETB Spent" },
          ].map((stat, i) => (
            <div key={i} className="bg-card rounded-card shadow-card p-3 text-center border-t-[3px] border-t-primary">
              <p className="text-[20px] mb-0.5">{stat.icon}</p>
              <p className="font-display text-[16px] text-primary">{stat.value}</p>
              <p className="text-muted text-[11px] font-body">{stat.label}</p>
            </div>
          ))}
        </div>

        {/* Club News */}
        <div className="px-4 mb-4">
          <h3 className="font-display text-[16px] text-primary mb-3">Club News</h3>
          <div className="bg-card rounded-card shadow-card border-t-[3px] border-t-accent p-4">
            <h4 className="font-display text-[14px] text-primary mb-1">Court C Resurfacing</h4>
            <p className="text-muted text-[13px] font-body mb-2">
              Court C-Bombardier will be unavailable 15–17 March for resurfacing.
            </p>
            <span className="text-muted text-[11px] font-body">Mar 7, 2026</span>
          </div>
        </div>
      </div>

      <BottomNav />
    </div>
  );
};

export default HomeDashboard;
