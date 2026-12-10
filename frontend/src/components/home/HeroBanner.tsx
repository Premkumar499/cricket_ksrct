import heroBanner from "@/assets/try-2.webp";
import { Button } from "@/components/ui/button";
import { CalendarDays, Users } from "lucide-react";
import { motion, useReducedMotion } from "framer-motion";
import { Link } from "react-router-dom";

const HeroBanner = () => {
  const prefersReducedMotion = useReducedMotion();

  return (
    <section aria-label="Tournament Hero Banner" className="w-full">
      {/* Full-Width Banner Container with Seamless Alpha Mask Blend */}
      <motion.div
        initial={prefersReducedMotion ? false : { opacity: 0.96 }}
        animate={{ opacity: 1 }}
        transition={{ duration: 0.45, ease: "easeOut" }}
        className="relative w-full overflow-hidden"
        style={{
          maskImage: "linear-gradient(to bottom, black 0%, black 76%, transparent 100%)",
          WebkitMaskImage: "linear-gradient(to bottom, black 0%, black 76%, transparent 100%)",
        }}
      >
        <img
          src={heroBanner}
          alt="South Zone Inter-University Men's Cricket Tournament 2026-27"
          className="w-full h-auto block"
        />
        <div
          aria-hidden="true"
          className="absolute inset-x-0 top-0 h-5 bg-gradient-to-b from-background/50 to-transparent pointer-events-none"
        />
      </motion.div>

      {/* Primary Action Bar */}
      <div className="relative z-20 mt-2 sm:-mt-6 px-4 pb-3 max-w-7xl mx-auto">
        <div className="flex flex-row items-center justify-center gap-2 sm:gap-3">
          <Link to="/schedule" className="w-auto">
            <Button
              size="sm"
              className="w-auto h-8 sm:h-11 bg-primary text-primary-foreground text-xs sm:text-base font-semibold px-3.5 sm:px-7 shadow-md shadow-primary/20 transition-all duration-200 cursor-pointer gap-1.5 sm:gap-2"
            >
              <CalendarDays className="w-3.5 h-3.5 sm:w-4 sm:h-4" />
              View Schedule
            </Button>
          </Link>
          <Link to="/teams" className="w-auto">
            <Button
              size="sm"
              variant="outline"
              className="w-auto h-8 sm:h-11 bg-white text-slate-900 text-xs sm:text-base font-semibold px-3.5 sm:px-7 border border-slate-200 transition-all duration-200 cursor-pointer gap-1.5 sm:gap-2"
            >
              <Users className="w-3.5 h-3.5 sm:w-4 sm:h-4 text-primary" />
              Participating Teams
            </Button>
          </Link>
        </div>
      </div>
    </section>
  );
};

export default HeroBanner;
