import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { ChevronLeft, ChevronRight, Plane, X, Clock, Info } from "lucide-react";
import StatusBar from "@/components/StatusBar";
import BottomNav from "@/components/BottomNav";
import { useNavigate } from "react-router-dom";

const courts = ["A-Airbus", "B-Boeing", "C-Bombardier"];
const times = [
  "6:00 AM","7:00 AM","8:00 AM","9:00 AM","10:00 AM","11:00 AM",
  "12:00 PM","1:00 PM","2:00 PM","3:00 PM","4:00 PM",
  "5:00 PM","6:00 PM","7:00 PM","8:00 PM","9:00 PM","10:00 PM",
];

type SlotStatus = "past" | "free" | "occupied" | "mine";

const getSlotStatus = (timeIdx: number, courtIdx: number): SlotStatus => {
  if (timeIdx < 5) return "past";
  if (timeIdx === 11 && courtIdx === 0) return "mine";
  if ((timeIdx === 7 && courtIdx === 1) || (timeIdx === 9 && courtIdx === 2) || (timeIdx === 11 && courtIdx === 1)) return "occupied";
  return "free";
};

const CourtCalendar = () => {
  const navigate = useNavigate();
  const [selectedSlot, setSelectedSlot] = useState<{ time: string; court: string } | null>(null);
  const [duration, setDuration] = useState<1 | 2>(1);

  return (
    <div className="h-full flex flex-col relative bg-background">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        {/* Date nav */}
        <div className="flex items-center justify-between px-4 pb-3">
          <button className="btn-press p-1"><ChevronLeft size={20} className="text-primary" /></button>
          <div className="flex items-center gap-3">
            <button className="border border-primary text-primary text-[12px] font-display px-3 py-1 rounded-pill btn-press">Today</button>
            <span className="font-display text-[14px] text-primary">Mon, Mar 9 2026</span>
          </div>
          <button className="btn-press p-1"><ChevronRight size={20} className="text-primary" /></button>
        </div>
      </div>

      {/* Grid */}
      <div className="flex-1 overflow-auto pb-24">
        {/* Court headers */}
        <div className="flex sticky top-0 bg-card z-20 border-b border-border">
          <div className="w-[72px] flex-shrink-0" />
          {courts.map((court) => (
            <div key={court} className="flex-1 flex flex-col items-center py-2">
              <Plane size={12} className="text-secondary mb-0.5" />
              <span className="font-display text-[11px] text-primary">{court}</span>
            </div>
          ))}
        </div>

        {/* Time rows */}
        {times.map((time, ti) => (
          <div key={time} className="flex border-b border-border/50">
            <div className="w-[72px] flex-shrink-0 py-2 px-2 text-right">
              <p className="font-display text-[11px] text-primary leading-none">{time}</p>
              <p className="text-muted text-[10px] font-body">to {times[ti + 1] || "11 PM"}</p>
            </div>
            {courts.map((court, ci) => {
              const status = getSlotStatus(ti, ci);
              return (
                <button
                  key={court}
                  disabled={status !== "free"}
                  onClick={() => status === "free" && setSelectedSlot({ time, court })}
                  className={`flex-1 h-[56px] m-0.5 rounded flex items-center justify-center text-[11px] font-body transition-all btn-press ${
                    status === "past" ? "bg-background text-past" :
                    status === "free" ? "bg-card border-l-[3px] border-l-success hover:bg-success/5" :
                    status === "occupied" ? "bg-occupied/80 text-primary-foreground rounded" :
                    "bg-accent text-accent-foreground rounded-lg"
                  }`}
                >
                  {status === "past" && "Past"}
                  {status === "free" && <span className="text-success font-medium">Free</span>}
                  {status === "occupied" && "Occupied"}
                  {status === "mine" && <span className="font-display text-[11px]">⭐ My Booking</span>}
                </button>
              );
            })}
          </div>
        ))}
      </div>

      {/* Bottom Sheet */}
      <AnimatePresence>
        {selectedSlot && (
          <>
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 0.3 }}
              exit={{ opacity: 0 }}
              onClick={() => setSelectedSlot(null)}
              className="absolute inset-0 bg-foreground z-30"
            />
            <motion.div
              initial={{ y: "100%" }}
              animate={{ y: 0 }}
              exit={{ y: "100%" }}
              transition={{ type: "spring", damping: 25, stiffness: 300 }}
              className="absolute bottom-0 left-0 right-0 bg-card rounded-t-sheet shadow-modal z-40 px-6 pb-8 pt-3"
            >
              <div className="w-10 h-1 bg-border rounded-full mx-auto mb-4" />
              <div className="flex items-center justify-between mb-4">
                <div className="flex items-center gap-2">
                  <Plane size={18} className="text-accent" />
                  <h3 className="font-display text-[20px] text-primary">{selectedSlot.court} Court</h3>
                </div>
                <button onClick={() => setSelectedSlot(null)} className="btn-press"><X size={20} className="text-muted" /></button>
              </div>

              <p className="text-foreground text-[14px] font-body mb-1">Monday, 9 March 2026</p>
              <p className="text-secondary text-[14px] font-body flex items-center gap-2 mb-4">
                <Clock size={16} /> {selectedSlot.time} – {selectedSlot.time.replace(/\d+/, (m) => String(Number(m) + 1))}
              </p>

              <div className="h-px bg-border mb-4" />

              {/* Duration */}
              <p className="text-[14px] font-body text-foreground mb-2">Select Duration:</p>
              <div className="flex gap-2 mb-4">
                {([1, 2] as const).map((d) => (
                  <button
                    key={d}
                    onClick={() => setDuration(d)}
                    className={`flex-1 h-10 rounded-pill font-display text-[14px] btn-press transition-colors ${
                      duration === d ? "bg-accent text-accent-foreground" : "border border-primary text-primary"
                    }`}
                  >
                    {d} Hour{d > 1 && "s"}
                  </button>
                ))}
              </div>

              {/* Price */}
              <div className="flex items-center gap-2 mb-1">
                <span className="font-display text-[28px] text-accent">{duration * 350} ETB</span>
                <button><Info size={14} className="text-muted" /></button>
              </div>
              <p className="text-muted text-[12px] font-body mb-4">Peak Rate (5PM–10PM)</p>

              <div className="bg-success/10 text-success text-[12px] font-body rounded-pill px-3 py-1.5 inline-flex items-center gap-1 mb-5">
                ✓ Next slot also free — 2 hours available
              </div>

              <button
                onClick={() => { setSelectedSlot(null); navigate("/booking/confirm"); }}
                className="w-full h-[52px] bg-accent rounded-btn font-display text-[15px] text-accent-foreground btn-press flex items-center justify-center gap-2"
              >
                <span className="w-5 h-5 rounded-full bg-telebirr flex items-center justify-center text-[10px] text-telebirr-foreground font-bold">T</span>
                Book & Pay with Telebirr
              </button>
              <button onClick={() => setSelectedSlot(null)} className="w-full text-muted text-[14px] font-body mt-3 text-center">
                Cancel
              </button>
            </motion.div>
          </>
        )}
      </AnimatePresence>

      <BottomNav />
    </div>
  );
};

export default CourtCalendar;
