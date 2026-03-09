import { ReactNode } from "react";

interface MobileFrameProps {
  children: ReactNode;
}

const MobileFrame = ({ children }: MobileFrameProps) => {
  return (
    <div className="flex items-center justify-center min-h-screen bg-gradient-to-br from-[hsl(211,53%,15%)] to-[hsl(211,53%,25%)] p-4">
      <div className="relative w-[390px] h-[844px] rounded-[48px] bg-foreground shadow-2xl overflow-hidden border-[8px] border-[hsl(215,30%,20%)]">
        {/* Notch */}
        <div className="absolute top-0 left-1/2 -translate-x-1/2 w-[160px] h-[34px] bg-foreground rounded-b-[20px] z-50" />
        {/* Screen */}
        <div className="w-full h-full rounded-[40px] overflow-hidden bg-background relative">
          {children}
        </div>
      </div>
    </div>
  );
};

export default MobileFrame;
