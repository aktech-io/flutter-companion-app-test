import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { ArrowLeft, Plane, Pencil, Lock, CheckSquare } from "lucide-react";
import StatusBar from "@/components/StatusBar";

const BookingConfirm = () => {
  const navigate = useNavigate();
  const [agreed, setAgreed] = useState(false);

  return (
    <div className="h-full flex flex-col bg-background overflow-y-auto">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        <div className="flex items-center gap-3 px-4 pb-3">
          <button onClick={() => navigate(-1)} className="btn-press"><ArrowLeft size={22} className="text-primary" /></button>
          <h2 className="font-display text-[22px] text-primary">Booking Summary</h2>
        </div>
      </div>

      <div className="px-4 py-4 flex-1 flex flex-col">
        {/* Summary card */}
        <div className="bg-card rounded-card shadow-card border-t-[4px] border-t-primary p-4 mb-4">
          <div className="flex items-center gap-2 mb-3">
            <Plane size={18} className="text-accent" />
            <span className="font-display text-[18px] text-primary">A-Airbus Court</span>
          </div>
          <div className="space-y-1.5 text-[14px] font-body text-foreground">
            <p>📅 Monday, 9 March 2026</p>
            <p>🕐 5:00 PM – 6:00 PM</p>
            <p>⏱ 1 hour</p>
            <span className="inline-block bg-accent/15 text-accent text-[11px] font-display px-2 py-0.5 rounded-pill mt-1">Peak Rate</span>
          </div>
        </div>

        {/* Price breakdown */}
        <div className="bg-card rounded-card shadow-card p-4 mb-4">
          <div className="flex justify-between text-[14px] font-body text-foreground mb-2">
            <span>Court Fee (1hr × 350 ETB)</span>
            <span>350 ETB</span>
          </div>
          <div className="flex justify-between text-[14px] font-body text-success mb-3">
            <span>ALPA Member Discount (20%)</span>
            <span>–70 ETB</span>
          </div>
          <div className="h-px bg-border mb-3" />
          <div className="flex justify-between items-center">
            <span className="font-display text-[16px] text-primary">Total</span>
            <span className="font-display text-[20px] text-accent">280 ETB</span>
          </div>
        </div>

        {/* Telebirr */}
        <div className="bg-card rounded-card shadow-card p-4 mb-4">
          <div className="flex items-center gap-2 mb-3">
            <span className="w-6 h-6 rounded-full bg-telebirr flex items-center justify-center text-[10px] text-telebirr-foreground font-bold">T</span>
            <span className="font-display text-[14px] text-primary">Pay via Telebirr</span>
          </div>
          <div className="flex items-center justify-between bg-primary/5 rounded-pill px-4 py-2.5 mb-2">
            <span className="text-[14px] font-body text-primary">+251 91 234 5678</span>
            <Pencil size={14} className="text-secondary" />
          </div>
          <p className="text-muted text-[12px] font-body">A USSD push will be sent to this number for authorization</p>
        </div>

        {/* Terms */}
        <button
          onClick={() => setAgreed(!agreed)}
          className="flex items-start gap-3 mb-6 text-left"
        >
          <div className={`w-5 h-5 rounded flex-shrink-0 mt-0.5 flex items-center justify-center border-2 ${agreed ? "bg-primary border-primary" : "border-border"}`}>
            {agreed && <CheckSquare size={14} className="text-primary-foreground" />}
          </div>
          <p className="text-muted text-[12px] font-body">I agree to ALPA Tennis booking terms and cancellation policy</p>
        </button>

        <div className="mt-auto pb-8">
          <button
            onClick={() => navigate("/booking/processing")}
            disabled={!agreed}
            className={`w-full h-[52px] rounded-btn font-display text-[15px] btn-press ${
              agreed ? "bg-accent text-accent-foreground shadow-[0_4px_16px_rgba(232,160,32,0.3)]" : "bg-border text-muted"
            }`}
          >
            Confirm & Pay 280 ETB
          </button>
          <p className="text-center text-muted text-[11px] font-body mt-3 flex items-center justify-center gap-1">
            <Lock size={12} /> Secured by Telebirr · Ethio Telecom
          </p>
        </div>
      </div>
    </div>
  );
};

export default BookingConfirm;
