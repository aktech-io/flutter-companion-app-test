import { useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import { Plane } from "lucide-react";

const Splash = () => {
  const navigate = useNavigate();

  useEffect(() => {
    const timer = setTimeout(() => navigate("/onboarding/1"), 3000);
    return () => clearTimeout(timer);
  }, [navigate]);

  return (
    <div className="h-full bg-primary relative overflow-hidden flex flex-col items-center justify-center">
      {/* Grid pattern */}
      <div
        className="absolute inset-0 opacity-5"
        style={{
          backgroundImage: `linear-gradient(45deg, white 1px, transparent 1px), linear-gradient(-45deg, white 1px, transparent 1px)`,
          backgroundSize: "40px 40px",
        }}
      />

      <motion.div
        initial={{ scale: 0.5, opacity: 0 }}
        animate={{ scale: 1, opacity: 1 }}
        transition={{ duration: 0.8, ease: "easeOut" }}
        className="flex flex-col items-center gap-4 z-10"
      >
        {/* Logo */}
        <div className="w-20 h-20 rounded-full bg-accent/20 flex items-center justify-center">
          <div className="relative">
            <div className="w-12 h-12 rounded-full border-[3px] border-primary-foreground border-dashed" />
            <Plane size={20} className="text-primary-foreground absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 rotate-[-30deg]" />
          </div>
        </div>

        <h1 className="font-display text-[32px] font-bold text-primary-foreground tracking-[6px]">
          ALPA TENNIS
        </h1>
        <p className="text-secondary text-[14px] tracking-[3px] uppercase font-body">
          Book. Play. Fly.
        </p>
      </motion.div>

      {/* Loading bar */}
      <div className="absolute bottom-20 left-12 right-12 h-[3px] bg-primary-foreground/20 rounded-full overflow-hidden">
        <motion.div
          initial={{ x: "-100%" }}
          animate={{ x: "100%" }}
          transition={{ duration: 2, ease: "easeInOut", repeat: Infinity }}
          className="h-full w-1/2 bg-accent rounded-full"
        />
      </div>

      <p className="absolute bottom-8 text-primary-foreground/40 text-[11px] font-body">
        © 2026 Ethiopian Airlines Pilots Association
      </p>
    </div>
  );
};

export default Splash;
