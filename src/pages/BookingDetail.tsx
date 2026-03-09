import { useNavigate } from "react-router-dom";
import { ArrowLeft, Plane, Calendar, Clock, Timer, QrCode, ChevronRight } from "lucide-react";
import StatusBar from "@/components/StatusBar";

const BookingDetail = () => {
  const navigate = useNavigate();

  return (
    <div className="h-full flex flex-col bg-background overflow-y-auto">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        <div className="flex items-center gap-3 px-4 pb-3">
          <button onClick={() => navigate(-1)} className="btn-press"><ArrowLeft size={22} className="text-primary" /></button>
          <h2 className="font-display text-[22px] text-primary">Booking Details</h2>
        </div>
      </div>

      {/* Status banner */}
      <div className="bg-success px-6 py-3">
        <p className="text-success-foreground font-display text-[14px]">✓ Confirmed</p>
      </div>

      <div className="px-4 py-4 space-y-4">
        {/* Court card */}
        <div className="bg-gradient-to-br from-primary to-[hsl(211,53%,30%)] rounded-card p-5 relative overflow-hidden">
          <div className="absolute inset-0 opacity-5" style={{ backgroundImage: "radial-gradient(circle, white 1px, transparent 1px)", backgroundSize: "20px 20px" }} />
          <div className="flex items-center gap-2 mb-3 relative z-10">
            <Plane size={18} className="text-accent" />
            <span className="font-display text-[20px] text-primary-foreground">A-Airbus Court</span>
          </div>
          <div className="space-y-1.5 text-primary-foreground/80 text-[14px] font-body relative z-10">
            <p className="flex items-center gap-2"><Calendar size={14} /> Monday, 9 March 2026</p>
            <p className="flex items-center gap-2"><Clock size={14} /> 5:00 PM – 6:00 PM</p>
            <p className="flex items-center gap-2"><Timer size={14} /> 1 hour</p>
          </div>
        </div>

        {/* Payment card */}
        <div className="bg-card rounded-card shadow-card p-4">
          <div className="flex items-center gap-2 mb-3">
            <span className="w-6 h-6 rounded-full bg-telebirr flex items-center justify-center text-[10px] text-telebirr-foreground font-bold">T</span>
            <span className="font-display text-[14px] text-primary">Payment Details</span>
          </div>
          <div className="space-y-2 text-[14px] font-body">
            <div className="flex justify-between">
              <span className="text-muted">Amount Paid</span>
              <span className="text-accent font-display">280 ETB</span>
            </div>
            <div className="flex justify-between">
              <span className="text-muted">Reference</span>
              <span className="font-mono text-secondary text-[13px]">TLB-20260309-4821</span>
            </div>
            <div className="flex justify-between">
              <span className="text-muted">Payment Date</span>
              <span className="text-foreground">9 Mar 2026, 1:15 PM</span>
            </div>
          </div>
          <button className="text-secondary text-[13px] font-body mt-3">View Receipt →</button>
        </div>

        {/* Actions */}
        <div className="bg-card rounded-card shadow-card overflow-hidden">
          <button className="w-full flex items-center justify-between px-4 py-3.5 border-b border-border btn-press">
            <span className="text-secondary text-[14px] font-body">Reschedule Booking</span>
            <ChevronRight size={16} className="text-secondary" />
          </button>
          <button className="w-full flex items-center justify-between px-4 py-3.5 btn-press">
            <span className="text-destructive text-[14px] font-body">Cancel Booking</span>
            <ChevronRight size={16} className="text-destructive" />
          </button>
        </div>

        {/* QR */}
        <div className="bg-card rounded-card shadow-card p-6 flex flex-col items-center">
          <div className="w-[140px] h-[140px] border-2 border-primary/20 rounded-lg flex items-center justify-center mb-3">
            <div className="grid grid-cols-8 grid-rows-8 gap-0.5 w-[110px] h-[110px]">
              {Array.from({ length: 64 }).map((_, i) => (
                <div key={i} className={`w-full h-full ${Math.random() > 0.4 ? "bg-primary" : "bg-card"}`} />
              ))}
            </div>
          </div>
          <p className="text-muted text-[12px] font-body">This QR code is your entry pass</p>
        </div>
      </div>
    </div>
  );
};

export default BookingDetail;
