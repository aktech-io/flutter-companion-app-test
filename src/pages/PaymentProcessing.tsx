import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";

const PaymentProcessing = () => {
  const navigate = useNavigate();
  const [seconds, setSeconds] = useState(42);

  useEffect(() => {
    const interval = setInterval(() => setSeconds((s) => Math.max(0, s - 1)), 1000);
    const timeout = setTimeout(() => navigate("/booking/success"), 4000);
    return () => { clearInterval(interval); clearTimeout(timeout); };
  }, [navigate]);

  const formatTime = (s: number) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;

  return (
    <div className="h-full bg-primary flex flex-col items-center justify-center relative overflow-hidden">
      {/* Pulse rings */}
      {[0, 1, 2].map((i) => (
        <motion.div
          key={i}
          className="absolute w-24 h-24 rounded-full border-2 border-telebirr"
          animate={{ scale: [1, 2.5], opacity: [0.5, 0] }}
          transition={{ duration: 1.5, repeat: Infinity, delay: i * 0.5, ease: "easeOut" }}
        />
      ))}

      {/* Telebirr icon */}
      <div className="w-16 h-16 rounded-full bg-telebirr flex items-center justify-center mb-6 z-10">
        <span className="text-telebirr-foreground font-display text-[24px]">T</span>
      </div>

      <h2 className="font-display text-[22px] text-primary-foreground mb-2 z-10">Payment Pending</h2>
      <p className="text-primary-foreground/70 text-[14px] font-body text-center px-12 mb-6 z-10">
        Check your phone for the Telebirr USSD push
      </p>

      {/* Loading dots */}
      <div className="flex gap-2 mb-4 z-10">
        {[0, 1, 2].map((i) => (
          <motion.div
            key={i}
            className="w-2 h-2 rounded-full bg-accent"
            animate={{ opacity: [0.3, 1, 0.3] }}
            transition={{ duration: 1, repeat: Infinity, delay: i * 0.3 }}
          />
        ))}
      </div>

      <p className="font-mono text-secondary text-[16px] z-10">
        Waiting... {formatTime(seconds)}
      </p>

      {/* Bottom info */}
      <div className="absolute bottom-[120px] mx-8 bg-primary-foreground/10 rounded-card p-4 z-10">
        <p className="text-primary-foreground/60 text-[13px] font-body text-center">
          Booking is held for 5 minutes. Slot will be released if payment times out.
        </p>
      </div>

      <button className="absolute bottom-[80px] text-secondary text-[14px] font-body z-10">
        Having trouble?
      </button>
    </div>
  );
};

export default PaymentProcessing;
