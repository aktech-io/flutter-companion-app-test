import { useNavigate, useParams } from "react-router-dom";
import { motion, AnimatePresence } from "framer-motion";
import { Plane, Smartphone, Bell, ChevronRight } from "lucide-react";

const slides = [
  {
    icon: Plane,
    gradient: "from-secondary to-primary",
    title: "Courts at Altitude",
    description: "Book any of ALPA's 3 premium courts — A-Airbus, B-Boeing, or C-Bombardier — from your phone in seconds.",
  },
  {
    icon: Smartphone,
    gradient: "from-[hsl(268,55%,40%)] to-primary",
    title: "Pay with Telebirr",
    description: "No cash, no queues. Pay your court fee instantly using Telebirr mobile money and get confirmed in seconds.",
  },
  {
    icon: Bell,
    gradient: "from-accent to-primary",
    title: "Never Miss a Session",
    description: "Get reminders 24 hours and 1 hour before your booking. Manage, reschedule, or cancel from the app.",
  },
];

const Onboarding = () => {
  const { step } = useParams();
  const navigate = useNavigate();
  const index = Math.min(Math.max(Number(step) - 1, 0), 2);
  const slide = slides[index];

  const handleNext = () => {
    if (index < 2) navigate(`/onboarding/${index + 2}`);
    else navigate("/login");
  };

  return (
    <div className="h-full flex flex-col relative">
      {/* Skip */}
      <button
        onClick={() => navigate("/login")}
        className="absolute top-[46px] right-5 z-20 text-secondary text-[14px] font-body btn-press"
      >
        Skip
      </button>

      {/* Illustration area */}
      <AnimatePresence mode="wait">
        <motion.div
          key={index}
          initial={{ opacity: 0, x: 40 }}
          animate={{ opacity: 1, x: 0 }}
          exit={{ opacity: 0, x: -40 }}
          transition={{ duration: 0.3 }}
          className={`flex-[6] bg-gradient-to-b ${slide.gradient} flex items-center justify-center relative overflow-hidden`}
        >
          <div
            className="absolute inset-0 opacity-5"
            style={{
              backgroundImage: `radial-gradient(circle at 30% 50%, white 1px, transparent 1px)`,
              backgroundSize: "30px 30px",
            }}
          />
          <div className="w-32 h-32 rounded-full bg-primary-foreground/10 flex items-center justify-center">
            <slide.icon size={64} className="text-primary-foreground" />
          </div>
        </motion.div>
      </AnimatePresence>

      {/* Content card */}
      <div className="flex-[4] bg-card rounded-t-sheet -mt-6 relative z-10 flex flex-col px-8 pt-8 pb-8">
        <AnimatePresence mode="wait">
          <motion.div
            key={index}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -20 }}
            transition={{ duration: 0.3 }}
            className="flex-1"
          >
            <h2 className="font-display text-[26px] text-primary mb-3">{slide.title}</h2>
            <p className="text-muted text-[14px] font-body leading-relaxed">{slide.description}</p>
          </motion.div>
        </AnimatePresence>

        {/* Dots */}
        <div className="flex items-center gap-2 mb-6">
          {[0, 1, 2].map((i) => (
            <div
              key={i}
              className={`h-2 rounded-full transition-all duration-300 ${
                i === index ? "w-6 bg-accent" : "w-2 bg-primary/30"
              }`}
            />
          ))}
        </div>

        {/* Buttons */}
        {index < 2 ? (
          <button
            onClick={handleNext}
            className="w-full h-[52px] bg-accent rounded-btn font-display text-[15px] text-accent-foreground flex items-center justify-center gap-2 btn-press"
          >
            Next <ChevronRight size={18} />
          </button>
        ) : (
          <div className="flex flex-col gap-3">
            <button
              onClick={() => navigate("/login")}
              className="w-full h-[52px] bg-accent rounded-btn font-display text-[15px] text-accent-foreground btn-press"
            >
              Get Started
            </button>
            <button
              onClick={() => navigate("/login")}
              className="text-secondary text-[14px] font-body"
            >
              Already a member? <span className="font-medium underline">Sign In</span>
            </button>
          </div>
        )}
      </div>
    </div>
  );
};

export default Onboarding;
