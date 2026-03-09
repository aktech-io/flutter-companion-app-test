import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import { Mail, Lock, Eye, EyeOff, ScanFace, Plane } from "lucide-react";

const Login = () => {
  const navigate = useNavigate();
  const [showPassword, setShowPassword] = useState(false);

  return (
    <div className="h-full flex flex-col bg-card relative overflow-y-auto">
      {/* Navy wave header */}
      <div className="relative h-[180px] bg-primary overflow-hidden flex-shrink-0">
        <svg viewBox="0 0 390 180" className="absolute bottom-0 w-full" preserveAspectRatio="none">
          <path
            d="M0 120 Q100 180 200 140 Q300 100 390 140 L390 180 L0 180 Z"
            fill="hsl(var(--background))"
          />
        </svg>
        <div className="flex flex-col items-center pt-[52px] relative z-10">
          <div className="w-12 h-12 rounded-full bg-accent/20 flex items-center justify-center mb-2">
            <Plane size={20} className="text-primary-foreground rotate-[-30deg]" />
          </div>
          <span className="text-primary-foreground font-display text-[18px] tracking-[4px]">ALPA TENNIS</span>
        </div>
      </div>

      {/* Form */}
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="px-6 pt-4 pb-8 flex-1 flex flex-col"
      >
        <h2 className="font-display text-[24px] text-primary mb-1">Welcome Back</h2>
        <p className="text-muted text-[14px] font-body mb-6">Sign in to your ALPA account</p>

        {/* Email */}
        <div className="relative mb-4">
          <Mail size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-secondary" />
          <input
            type="email"
            placeholder="Email or EA Employee ID"
            className="w-full h-[52px] pl-12 pr-4 rounded-input border-[1.5px] border-border focus:border-secondary outline-none text-[14px] font-body bg-card text-foreground transition-colors"
          />
        </div>

        {/* Password */}
        <div className="relative mb-2">
          <Lock size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-secondary" />
          <input
            type={showPassword ? "text" : "password"}
            placeholder="Password"
            className="w-full h-[52px] pl-12 pr-12 rounded-input border-[1.5px] border-border focus:border-secondary outline-none text-[14px] font-body bg-card text-foreground transition-colors"
          />
          <button
            onClick={() => setShowPassword(!showPassword)}
            className="absolute right-4 top-1/2 -translate-y-1/2 text-muted"
          >
            {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
          </button>
        </div>

        <button className="self-end text-secondary text-[13px] font-body mb-6">
          Forgot Password?
        </button>

        {/* CTA */}
        <button
          onClick={() => navigate("/home")}
          className="w-full h-[52px] bg-accent rounded-btn font-display text-[16px] text-accent-foreground btn-press shadow-[0_4px_16px_rgba(232,160,32,0.3)]"
        >
          Sign In
        </button>

        {/* Biometric */}
        <div className="flex items-center gap-3 my-5">
          <div className="flex-1 h-px bg-border" />
          <span className="text-muted text-[13px] font-body">or</span>
          <div className="flex-1 h-px bg-border" />
        </div>

        <button className="flex items-center justify-center gap-2 text-secondary text-[14px] font-body mb-4">
          <ScanFace size={22} />
          Sign in with Face ID
        </button>

        {/* Register */}
        <div className="mt-auto text-center">
          <p className="text-muted text-[14px] font-body">
            New to ALPA Tennis?{" "}
            <button className="text-accent font-bold" onClick={() => navigate("/register/1")}>
              Register Now
            </button>
          </p>
        </div>
      </motion.div>
    </div>
  );
};

export default Login;
