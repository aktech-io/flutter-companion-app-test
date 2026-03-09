import { Signal, Wifi, Battery } from "lucide-react";

const StatusBar = ({ light = false }: { light?: boolean }) => {
  const textClass = light ? "text-primary-foreground" : "text-foreground";
  return (
    <div className={`flex items-center justify-between px-6 pt-[38px] pb-2 ${textClass}`}>
      <span className="text-[14px] font-semibold font-body">9:41</span>
      <div className="flex items-center gap-1.5">
        <Signal size={14} />
        <Wifi size={14} />
        <Battery size={14} />
      </div>
    </div>
  );
};

export default StatusBar;
