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
      <div className="relative z-20 -mt-6 px-4 pb-3 max-w-7xl mx-auto">
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-center gap-3">
          <Link to="/schedule" className="w-full sm:w-auto">
            <Button
              size="lg"
              className="w-full sm:w-auto min-h-[44px] bg-primary hover:bg-primary/90 text-primary-foreground font-semibold px-7 shadow-md shadow-primary/20 transition-all duration-200 cursor-pointer gap-2"
            >
              <CalendarDays className="w-4 h-4" />
              View Schedule
            </Button>
          </Link>
          <Link to="/teams" className="w-full sm:w-auto">
            <Button
              size="lg"
              variant="outline"
              className="w-full sm:w-auto min-h-[44px] bg-white hover:bg-slate-50 text-slate-900 font-semibold px-7 border border-slate-200 transition-all duration-200 cursor-pointer gap-2"
            >
              <Users className="w-4 h-4 text-primary" />
              Participating Teams
            </Button>
          </Link>
        </div>
      </div>
    </section>
  );
};

export default HeroBanner;
