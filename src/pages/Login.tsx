import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import { Mail, Lock, Eye, EyeOff, ScanFace, Plane } from "lucide-react";

const Login = () => {
  const navigate = useNavigate();
  const [showPassword, setShowPassword] = useState(false);

  return (
    <div className="h-full flex flex-col bg-background relative overflow-hidden">
      {/* Full navy header with wave — taller for breathing room */}
      <div className="relative h-[240px] bg-primary flex-shrink-0">
        {/* Subtle radial glow */}
        <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_center_top,hsl(var(--secondary)/0.25),transparent_70%)]" />
        
        <svg viewBox="0 0 390 240" className="absolute bottom-0 w-full" preserveAspectRatio="none">
          <path
            d="M0 180 Q100 240 200 200 Q300 160 390 200 L390 240 L0 240 Z"
            fill="hsl(var(--background))"
          />
        </svg>

        <motion.div
          initial={{ opacity: 0, scale: 0.8 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ duration: 0.5 }}
          className="flex flex-col items-center pt-[60px] relative z-10"
        >
          <div className="w-16 h-16 rounded-2xl bg-accent/20 backdrop-blur-sm flex items-center justify-center mb-3 border border-accent/30">
            <Plane size={28} className="text-accent rotate-[-30deg]" />
          </div>
          <span className="text-primary-foreground font-display text-[20px] tracking-[5px]">
            ALPA TENNIS
          </span>
          <span className="text-primary-foreground/50 font-body text-[12px] tracking-[2px] mt-1">
            BOOK · PLAY · FLY
          </span>
        </motion.div>
      </div>

      {/* Form area — vertically fills remaining space */}
      <motion.div
        initial={{ opacity: 0, y: 30 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.2, duration: 0.5 }}
        className="flex-1 flex flex-col px-7 pt-2 pb-10 justify-between"
      >
        <div>
          <h2 className="font-display text-[26px] text-foreground mb-1">Welcome Back</h2>
          <p className="text-muted text-[14px] font-body mb-8">
            Sign in to your ALPA account
          </p>

          {/* Email field */}
          <div className="relative mb-4">
            <Mail size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-muted" />
            <input
              type="email"
              placeholder="Email or EA Employee ID"
              className="w-full h-[54px] pl-12 pr-4 rounded-xl border-[1.5px] border-border bg-card text-foreground placeholder:text-muted/60 focus:border-secondary focus:ring-2 focus:ring-secondary/20 outline-none text-[14px] font-body transition-all duration-200"
            />
          </div>

          {/* Password field */}
          <div className="relative mb-3">
            <Lock size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-muted" />
            <input
              type={showPassword ? "text" : "password"}
              placeholder="Password"
              className="w-full h-[54px] pl-12 pr-12 rounded-xl border-[1.5px] border-border bg-card text-foreground placeholder:text-muted/60 focus:border-secondary focus:ring-2 focus:ring-secondary/20 outline-none text-[14px] font-body transition-all duration-200"
            />
            <button
              onClick={() => setShowPassword(!showPassword)}
              className="absolute right-4 top-1/2 -translate-y-1/2 text-muted hover:text-foreground transition-colors"
            >
              {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
            </button>
          </div>

          <button className="self-end w-full text-right text-secondary text-[13px] font-body font-medium mb-8">
            Forgot Password?
          </button>

          {/* Sign In button */}
          <button
            onClick={() => navigate("/home")}
            className="w-full h-[54px] bg-accent rounded-xl font-display text-[16px] text-accent-foreground btn-press shadow-[0_6px_20px_hsl(var(--accent)/0.35)] hover:shadow-[0_8px_28px_hsl(var(--accent)/0.45)] transition-all duration-200"
          >
            Sign In
          </button>

          {/* Divider */}
          <div className="flex items-center gap-3 my-6">
            <div className="flex-1 h-px bg-border" />
            <span className="text-muted text-[13px] font-body">or</span>
            <div className="flex-1 h-px bg-border" />
          </div>

          {/* Biometric */}
          <button className="w-full h-[50px] rounded-xl border-[1.5px] border-border bg-card flex items-center justify-center gap-2.5 text-secondary text-[14px] font-body font-medium hover:bg-secondary/5 transition-colors duration-200">
            <ScanFace size={22} />
            Sign in with Face ID
          </button>
        </div>

        {/* Register link pinned to bottom */}
        <div className="text-center pt-6">
          <p className="text-muted text-[14px] font-body">
            New to ALPA Tennis?{" "}
            <button
              className="text-accent font-bold hover:underline"
              onClick={() => navigate("/register/1")}
            >
              Register Now
            </button>
          </p>
        </div>
      </motion.div>
    </div>
  );
};

export default Login;
