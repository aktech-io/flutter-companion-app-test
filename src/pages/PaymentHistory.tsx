import { ArrowLeft, Plane } from "lucide-react";
import { useNavigate } from "react-router-dom";
import StatusBar from "@/components/StatusBar";

const transactions = [
  { court: "A-Airbus", date: "9 Mar", time: "1 hour · 5:00 PM", amount: "–280 ETB", status: "Success", type: "payment" },
  { court: "B-Boeing", date: "7 Mar", time: "1 hour · 7:00 AM", amount: "–200 ETB", status: "Success", type: "payment" },
  { court: "A-Airbus", date: "6 Mar", time: "Cancellation refund", amount: "+140 ETB", status: "Refunded", type: "refund" },
  { court: "C-Bombardier", date: "4 Mar", time: "1 hour · 4:00 PM", amount: "–350 ETB", status: "Failed", type: "failed" },
];

const statusColors: Record<string, string> = {
  Success: "bg-success/15 text-success",
  Refunded: "bg-success/15 text-success",
  Failed: "bg-destructive/15 text-destructive",
};

const PaymentHistory = () => {
  const navigate = useNavigate();

  return (
    <div className="h-full flex flex-col bg-background overflow-y-auto">
      <div className="bg-card flex-shrink-0">
        <StatusBar />
        <div className="flex items-center gap-3 px-4 pb-3">
          <button onClick={() => navigate(-1)} className="btn-press"><ArrowLeft size={22} className="text-primary" /></button>
          <h2 className="font-display text-[22px] text-primary">Payment History</h2>
        </div>
      </div>

      <div className="px-4 py-3">
        {/* Filters */}
        <div className="flex gap-2 mb-4 overflow-x-auto">
          {["All", "Payments", "Refunds", "Failed"].map((f, i) => (
            <button
              key={f}
              className={`px-3 py-1.5 rounded-pill text-[12px] font-display btn-press whitespace-nowrap ${
                i === 0 ? "bg-accent text-accent-foreground" : "border border-muted text-muted"
              }`}
            >
              {f}
            </button>
          ))}
        </div>

        <p className="text-primary font-display text-[14px] uppercase mb-3">March 2026</p>

        {transactions.map((tx, i) => (
          <div key={i} className="bg-card rounded-card shadow-card p-4 mb-3 flex items-center gap-3">
            <div className="w-10 h-10 rounded-full bg-telebirr flex items-center justify-center flex-shrink-0">
              <span className="text-telebirr-foreground font-display text-[14px]">T</span>
            </div>
            <div className="flex-1 min-w-0">
              <p className="text-[14px] font-body font-bold text-primary truncate">Court {tx.court} · {tx.date}</p>
              <p className="text-muted text-[12px] font-body">{tx.time}</p>
            </div>
            <div className="text-right flex-shrink-0">
              <p className={`text-[14px] font-display ${tx.type === "refund" ? "text-success" : tx.type === "failed" ? "text-destructive line-through" : "text-accent"}`}>
                {tx.amount}
              </p>
              <span className={`text-[11px] font-display px-2 py-0.5 rounded-pill ${statusColors[tx.status]}`}>
                {tx.status}
              </span>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

export default PaymentHistory;
