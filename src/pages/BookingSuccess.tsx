import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import { Check, Download, CalendarPlus, Plane } from "lucide-react";
import { useEffect, useState } from "react";

const confettiColors = ["hsl(145,52%,42%)", "hsl(37,79%,52%)", "hsl(211,53%,23%)", "hsl(0,0%,100%)"];

const BookingSuccess = () => {
  const navigate = useNavigate();
  const [confetti, setConfetti] = useState<Array<{ x: number; color: string; delay: number; rotation: number }>>([]);

  useEffect(() => {
    setConfetti(
      Array.from({ length: 40 }, () => ({
        x: Math.random() * 390,
        color: confettiColors[Math.floor(Math.random() * confettiColors.length)],
        delay: Math.random() * 0.5,
        rotation: Math.random() * 360,
      }))
    );
  }, []);

  return (
    <div className="h-full bg-card flex flex-col overflow-y-auto relative">
      {/* Confetti */}
      {confetti.map((c, i) => (
        <motion.div
          key={i}
          initial={{ y: -20, x: c.x, opacity: 1, rotate: 0 }}
          animate={{ y: 500, opacity: 0, rotate: c.rotation + 720 }}
          transition={{ duration: 2, delay: c.delay, ease: "easeIn" }}
          className="absolute w-2 h-2 rounded-sm z-50 pointer-events-none"
          style={{ backgroundColor: c.color, left: 0 }}
        />
      ))}

      <div className="flex-1 flex flex-col items-center pt-[80px] px-6">
        {/* Checkmark */}
        <motion.div
          initial={{ scale: 0 }}
          animate={{ scale: 1 }}
          transition={{ type: "spring", damping: 12, delay: 0.3 }}
          className="w-24 h-24 rounded-full bg-success flex items-center justify-center mb-6"
        >
          <motion.div
            initial={{ pathLength: 0 }}
            animate={{ pathLength: 1 }}
          >
            <Check size={48} className="text-success-foreground" strokeWidth={3} />
          </motion.div>
        </motion.div>

        <h2 className="font-display text-[26px] text-primary text-center mb-2">Booking Confirmed!</h2>
        <p className="font-mono text-secondary text-[13px] text-center mb-6">
          Payment received · Ref: TLB-20260309-4821
        </p>

        {/* Booking card */}
        <div className="w-full bg-card rounded-card shadow-card border-l-4 border-l-success p-4 mb-6">
          <div className="flex items-center gap-2 mb-2">
            <Plane size={16} className="text-accent" />
            <span className="font-display text-[16px] text-primary">A-Airbus Court</span>
          </div>
          <p className="text-foreground text-[14px] font-body">Monday, 9 March 2026</p>
          <p className="text-foreground text-[14px] font-body">5:00 PM – 6:00 PM</p>
          <p className="text-success text-[14px] font-body mt-1">280 ETB via Telebirr ✓</p>
        </div>

        {/* QR Code placeholder */}
        <div className="w-[180px] h-[180px] border-2 border-primary/20 rounded-card flex items-center justify-center mb-2 bg-card">
          <div className="grid grid-cols-8 grid-rows-8 gap-0.5 w-[140px] h-[140px]">
            {Array.from({ length: 64 }).map((_, i) => (
              <div
                key={i}
                className={`w-full h-full ${Math.random() > 0.4 ? "bg-primary" : "bg-card"}`}
              />
            ))}
          </div>
        </div>
        <p className="text-muted text-[12px] font-body mb-6">Show this at the court entrance</p>

        {/* Action buttons */}
        <div className="flex gap-3 w-full mb-4">
          <button className="flex-1 h-11 border border-primary text-primary rounded-btn font-display text-[13px] btn-press flex items-center justify-center gap-2">
            <Download size={16} /> Receipt
          </button>
          <button className="flex-1 h-11 border border-secondary text-secondary rounded-btn font-display text-[13px] btn-press flex items-center justify-center gap-2">
            <CalendarPlus size={16} /> Calendar
          </button>
        </div>

        <button
          onClick={() => navigate("/home")}
          className="w-full h-[52px] bg-accent rounded-btn font-display text-[15px] text-accent-foreground btn-press mb-8"
        >
          Back to Home
        </button>
      </div>
    </div>
  );
};

export default BookingSuccess;
