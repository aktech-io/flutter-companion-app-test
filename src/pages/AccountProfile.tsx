import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import { Pencil, ChevronRight, User, Lock, Phone, Bell, Globe, HelpCircle, MessageSquare, FileText, Trash2, LogOut, Plane } from "lucide-react";
import StatusBar from "@/components/StatusBar";
import BottomNav from "@/components/BottomNav";

const menuSections = [
  {
    title: "Account",
    items: [
      { icon: User, label: "Edit Profile", color: "text-secondary" },
      { icon: Lock, label: "Change Password", color: "text-secondary" },
      { icon: Phone, label: "Linked Telebirr", sub: "+251 91 234 5678", color: "text-telebirr" },
    ],
  },
  {
    title: "Preferences",
    items: [
      { icon: Bell, label: "Notification Settings", color: "text-secondary", path: "/account/notifications" },
      { icon: Globe, label: "Language", sub: "English", color: "text-secondary" },
    ],
  },
  {
    title: "Support",
    items: [
      { icon: HelpCircle, label: "Help & FAQ", color: "text-secondary", path: "/help" },
      { icon: MessageSquare, label: "Contact Admin", color: "text-secondary" },
      { icon: FileText, label: "Terms & Privacy", color: "text-secondary" },
    ],
  },
];

const AccountProfile = () => {
  const navigate = useNavigate();

  return (
    <div className="h-full flex flex-col relative bg-background">
      {/* Header */}
      <div className="bg-gradient-to-br from-primary to-[hsl(211,53%,30%)] px-6 pb-8 flex-shrink-0 relative">
        <StatusBar light />
        <button className="absolute top-[46px] right-5 btn-press">
          <Pencil size={18} className="text-primary-foreground" />
        </button>
        <div className="flex flex-col items-center pt-2">
          <div className="w-20 h-20 rounded-full bg-accent/20 border-[3px] border-accent flex items-center justify-center mb-3">
            <span className="font-display text-[24px] text-primary-foreground">TB</span>
          </div>
          <h2 className="font-display text-[20px] text-primary-foreground">Capt. Tesfaye Bekele</h2>
          <p className="text-secondary text-[13px] font-body flex items-center gap-1">
            <Plane size={12} /> ALPA Full Member · ET-4821
          </p>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-3 gap-3 px-4 -mt-4 relative z-10 mb-4">
        {[
          { value: "12", label: "Sessions" },
          { value: "18h", label: "Played" },
          { value: "3,600", label: "ETB" },
        ].map((s, i) => (
          <div key={i} className="bg-card rounded-card shadow-card p-3 text-center">
            <p className="font-display text-[16px] text-primary">{s.value}</p>
            <p className="text-muted text-[11px] font-body">{s.label}</p>
          </div>
        ))}
      </div>

      {/* Menu */}
      <div className="flex-1 overflow-y-auto px-4 pb-24">
        {menuSections.map((section) => (
          <div key={section.title} className="mb-4">
            <p className="text-muted text-[11px] font-display uppercase tracking-wider mb-2 px-1">{section.title}</p>
            <div className="bg-card rounded-card shadow-card overflow-hidden">
              {section.items.map((item, i) => (
                <button
                  key={i}
                  onClick={() => item.path && navigate(item.path)}
                  className="w-full flex items-center gap-3 px-4 py-3.5 btn-press border-b border-border last:border-b-0"
                >
                  <item.icon size={18} className={item.color} />
                  <span className="flex-1 text-left text-[14px] font-body text-foreground">{item.label}</span>
                  {item.sub && <span className="text-muted text-[12px] font-body">{item.sub}</span>}
                  <ChevronRight size={16} className="text-muted" />
                </button>
              ))}
            </div>
          </div>
        ))}

        {/* Danger */}
        <div className="bg-card rounded-card shadow-card overflow-hidden mb-4">
          <button className="w-full flex items-center gap-3 px-4 py-3.5 btn-press">
            <Trash2 size={18} className="text-destructive" />
            <span className="flex-1 text-left text-[14px] font-body text-destructive">Delete Account</span>
            <ChevronRight size={16} className="text-destructive/50" />
          </button>
        </div>

        {/* Sign out */}
        <button
          onClick={() => navigate("/login")}
          className="w-full h-[48px] border border-primary text-primary rounded-btn font-display text-[14px] btn-press flex items-center justify-center gap-2 mb-6"
        >
          <LogOut size={16} /> Sign Out
        </button>
      </div>

      <BottomNav />
    </div>
  );
};

export default AccountProfile;
