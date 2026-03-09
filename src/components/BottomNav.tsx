import { Home, Calendar, Ticket, User } from "lucide-react";
import { useNavigate, useLocation } from "react-router-dom";

const tabs = [
  { icon: Home, label: "Home", path: "/home" },
  { icon: Calendar, label: "Calendar", path: "/calendar" },
  { icon: Ticket, label: "Bookings", path: "/bookings" },
  { icon: User, label: "Account", path: "/account" },
];

const BottomNav = () => {
  const navigate = useNavigate();
  const location = useLocation();

  return (
    <div className="absolute bottom-0 left-0 right-0 h-[88px] bg-primary shadow-nav flex items-start pt-2 px-2 z-40 rounded-b-[40px]">
      {tabs.map((tab) => {
        const isActive = location.pathname.startsWith(tab.path);
        return (
          <button
            key={tab.path}
            onClick={() => navigate(tab.path)}
            className="flex-1 flex flex-col items-center gap-1 py-2 btn-press"
          >
            {isActive && (
              <div className="w-1.5 h-1.5 rounded-full bg-accent mb-0.5" />
            )}
            {!isActive && <div className="w-1.5 h-1.5 mb-0.5" />}
            <tab.icon
              size={24}
              className={isActive ? "text-accent" : "text-primary-foreground opacity-60"}
            />
            <span
              className={`text-[11px] font-body ${
                isActive ? "text-accent font-medium" : "text-primary-foreground opacity-60"
              }`}
            >
              {tab.label}
            </span>
          </button>
        );
      })}
    </div>
  );
};

export default BottomNav;
