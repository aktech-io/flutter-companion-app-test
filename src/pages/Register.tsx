import { useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import { motion } from "framer-motion";
import { ArrowLeft, User, BadgeCheck, Mail, Calendar, Phone, Lock, Eye, EyeOff, Smartphone } from "lucide-react";

const Register = () => {
  const { step } = useParams();
  const navigate = useNavigate();
  const currentStep = Number(step) || 1;
  const [showPw, setShowPw] = useState(false);
  const [otp, setOtp] = useState(["", "", "", "", "", ""]);

  const handleOtpChange = (i: number, v: string) => {
    if (v.length > 1) return;
    const newOtp = [...otp];
    newOtp[i] = v;
    setOtp(newOtp);
  };

  const handleNext = () => {
    if (currentStep < 3) navigate(`/register/${currentStep + 1}`);
    else navigate("/home");
  };

  return (
    <div className="h-full flex flex-col bg-card overflow-y-auto">
      {/* Header */}
      <div className="flex items-center px-4 pt-[46px] pb-3 gap-3">
        <button onClick={() => currentStep > 1 ? navigate(`/register/${currentStep - 1}`) : navigate("/login")} className="btn-press">
          <ArrowLeft size={22} className="text-primary" />
        </button>
        <h2 className="font-display text-[20px] text-primary">Create Account</h2>
      </div>

      {/* Progress */}
      <div className="flex gap-2 px-6 mb-1">
        {[1, 2, 3].map((s) => (
          <div key={s} className={`flex-1 h-[4px] rounded-full ${s <= currentStep ? "bg-accent" : "bg-border"}`} />
        ))}
      </div>
      <p className="px-6 text-muted text-[12px] font-body mb-6">
        Step {currentStep} of 3 — {currentStep === 1 ? "Personal Details" : currentStep === 2 ? "Phone & Password" : "OTP Verification"}
      </p>

      <motion.div
        key={currentStep}
        initial={{ opacity: 0, x: 30 }}
        animate={{ opacity: 1, x: 0 }}
        className="px-6 flex-1 flex flex-col"
      >
        {currentStep === 1 && (
          <div className="flex flex-col gap-4">
            <InputField icon={<User size={18} />} placeholder="Full Name" />
            <InputField icon={<BadgeCheck size={18} />} placeholder="EA Employee / Pilot ID" hint="e.g. ET-1234" />
            <InputField icon={<Mail size={18} />} placeholder="Email Address" />
            <InputField icon={<Calendar size={18} />} placeholder="Date of Birth (optional)" />
          </div>
        )}

        {currentStep === 2 && (
          <div className="flex flex-col gap-4">
            <div className="relative">
              <div className="absolute left-3 top-1/2 -translate-y-1/2 flex items-center gap-1.5 text-[13px] font-body">
                <span>🇪🇹</span>
                <span className="text-primary font-medium bg-primary/5 px-2 py-0.5 rounded">+251</span>
              </div>
              <input
                type="tel"
                placeholder="Phone Number"
                className="w-full h-[52px] pl-[100px] pr-4 rounded-input border-[1.5px] border-border focus:border-secondary outline-none text-[14px] font-body bg-card text-foreground"
              />
            </div>
            <p className="text-muted text-[12px] font-body -mt-2">This must match your Telebirr account</p>

            <div className="relative">
              <Lock size={18} className="absolute left-4 top-4 text-secondary" />
              <input
                type={showPw ? "text" : "password"}
                placeholder="Password"
                className="w-full h-[52px] pl-12 pr-12 rounded-input border-[1.5px] border-border focus:border-secondary outline-none text-[14px] font-body bg-card text-foreground"
              />
              <button onClick={() => setShowPw(!showPw)} className="absolute right-4 top-4 text-muted">
                {showPw ? <EyeOff size={18} /> : <Eye size={18} />}
              </button>
            </div>
            <div className="flex gap-1">
              {[1, 2, 3, 4].map((i) => (
                <div key={i} className={`flex-1 h-1 rounded-full ${i <= 2 ? "bg-accent" : "bg-border"}`} />
              ))}
            </div>

            <InputField icon={<Lock size={18} />} placeholder="Confirm Password" type="password" />

            <div className="bg-secondary/10 rounded-card p-4 flex gap-3 items-start">
              <Smartphone size={20} className="text-secondary mt-0.5 flex-shrink-0" />
              <p className="text-[13px] text-muted font-body">We'll send a 6-digit OTP to your phone number to verify your identity.</p>
            </div>
          </div>
        )}

        {currentStep === 3 && (
          <div className="flex flex-col items-center pt-8">
            <div className="w-16 h-16 rounded-full bg-secondary/10 flex items-center justify-center mb-4">
              <Smartphone size={32} className="text-secondary" />
            </div>
            <h3 className="font-display text-[22px] text-primary mb-2">Verify Your Number</h3>
            <p className="text-muted text-[14px] font-body text-center mb-8">Enter the 6-digit code sent to +251 9X XXX XXXX</p>

            <div className="flex gap-2 mb-4">
              {otp.map((digit, i) => (
                <input
                  key={i}
                  type="text"
                  inputMode="numeric"
                  maxLength={1}
                  value={digit}
                  onChange={(e) => handleOtpChange(i, e.target.value)}
                  className={`w-12 h-14 text-center text-[22px] font-display rounded-input border-[2px] ${
                    digit ? "border-accent" : "border-border"
                  } focus:border-accent outline-none bg-card text-foreground`}
                />
              ))}
            </div>

            <p className="text-muted text-[13px] font-body">Resend in <span className="text-secondary">0:45</span></p>
          </div>
        )}

        <div className="mt-auto pb-8 pt-6">
          <button
            onClick={handleNext}
            className="w-full h-[52px] bg-accent rounded-btn font-display text-[15px] text-accent-foreground btn-press"
          >
            {currentStep === 3 ? "Verify & Continue" : "Continue"}
          </button>
          {currentStep === 1 && (
            <p className="text-center text-muted text-[12px] font-body italic mt-3">
              Your details are verified against EA records.
            </p>
          )}
        </div>
      </motion.div>
    </div>
  );
};

const InputField = ({ icon, placeholder, hint, type = "text" }: { icon: React.ReactNode; placeholder: string; hint?: string; type?: string }) => (
  <div>
    <div className="relative">
      <div className="absolute left-4 top-1/2 -translate-y-1/2 text-secondary">{icon}</div>
      <input
        type={type}
        placeholder={placeholder}
        className="w-full h-[52px] pl-12 pr-4 rounded-input border-[1.5px] border-border focus:border-secondary outline-none text-[14px] font-body bg-card text-foreground"
      />
    </div>
    {hint && <p className="text-muted text-[11px] font-body mt-1 ml-1">{hint}</p>}
  </div>
);

export default Register;
