import { useState } from "react";
import { ArrowLeft, Search, ChevronDown, ChevronRight, MessageSquare } from "lucide-react";
import { useNavigate } from "react-router-dom";
import StatusBar from "@/components/StatusBar";

const categories = ["Booking", "Payments", "Telebirr", "Account", "Courts"];

const faqs = [
  { q: "How do I pay with Telebirr?", a: "After selecting a court slot, tap 'Book & Pay with Telebirr'. A USSD push notification will be sent to your registered phone number. Enter your Telebirr PIN to confirm the payment.", cat: "Telebirr" },
  { q: "Can I cancel my booking?", a: "Yes. Go to My Bookings → select the booking → tap Cancel. A 50% refund applies if cancelled more than 2 hours before the slot.", cat: "Booking" },
  { q: "What are peak hours?", a: "Peak hours are 5:00 PM to 10:00 PM on weekdays and all day on weekends. Peak rate is 350 ETB/hour. Off-peak rate is 200 ETB/hour.", cat: "Courts" },
  { q: "How do I change my Telebirr number?", a: "Go to Account → Linked Telebirr → tap Edit. Enter your new number and verify with an OTP.", cat: "Telebirr" },
  { q: "What is the cancellation refund policy?", a: "Cancellations more than 2 hours before: 50% refund. Less than 2 hours: no refund. No-shows are charged full price.", cat: "Booking" },
];

const HelpFAQ = () => {
  const navigate = useNavigate();
  const [selectedCat, setSelectedCat] = useState<string | null>(null);
  const [openIdx, setOpenIdx] = useState<number | null>(null);

  const filtered = selectedCat ? faqs.filter((f) => f.cat === selectedCat) : faqs;

  return (
    <div className="h-full flex flex-col bg-background overflow-y-auto">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        <div className="flex items-center gap-3 px-4 pb-3">
          <button onClick={() => navigate(-1)} className="btn-press"><ArrowLeft size={22} className="text-primary" /></button>
          <h2 className="font-display text-[22px] text-primary">Help & FAQ</h2>
        </div>
      </div>

      <div className="px-4 py-3">
        {/* Search */}
        <div className="relative mb-4">
          <Search size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-muted" />
          <input
            placeholder="Search FAQs..."
            className="w-full h-[44px] pl-12 pr-4 rounded-pill border border-border bg-card text-[14px] font-body text-foreground outline-none focus:border-secondary"
          />
        </div>

        {/* Categories */}
        <div className="flex gap-2 overflow-x-auto pb-3 -mx-4 px-4">
          {categories.map((c) => (
            <button
              key={c}
              onClick={() => setSelectedCat(selectedCat === c ? null : c)}
              className={`px-3 py-1.5 rounded-pill text-[12px] font-display btn-press whitespace-nowrap transition-colors ${
                selectedCat === c ? "bg-accent text-accent-foreground" : "border border-muted text-muted"
              }`}
            >
              {c}
            </button>
          ))}
        </div>

        {/* FAQs */}
        {filtered.map((faq, i) => (
          <button
            key={i}
            onClick={() => setOpenIdx(openIdx === i ? null : i)}
            className="w-full bg-card rounded-card shadow-card p-4 mb-3 text-left"
          >
            <div className="flex items-center justify-between">
              <span className="text-[14px] font-body font-bold text-primary flex-1 pr-2">{faq.q}</span>
              {openIdx === i ? <ChevronDown size={18} className="text-muted flex-shrink-0" /> : <ChevronRight size={18} className="text-muted flex-shrink-0" />}
            </div>
            {openIdx === i && (
              <p className="text-[13px] font-body text-muted mt-3 leading-relaxed">{faq.a}</p>
            )}
          </button>
        ))}

        {/* Contact */}
        <div className="bg-primary rounded-card p-5 mt-4 mb-6">
          <p className="text-primary-foreground font-display text-[16px] mb-1">Still need help?</p>
          <p className="text-primary-foreground/60 text-[13px] font-body mb-4">Contact the ALPA Tennis admin team</p>
          <button className="h-10 px-6 bg-accent rounded-btn font-display text-[13px] text-accent-foreground btn-press flex items-center gap-2">
            <MessageSquare size={14} /> Message Admin
          </button>
        </div>
      </div>
    </div>
  );
};

export default HelpFAQ;
