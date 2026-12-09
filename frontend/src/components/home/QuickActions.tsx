import { Compass } from "lucide-react";
import { Link } from "react-router-dom";

export default function QuickActions() {
    return (
        <section className="px-4 py-6 max-w-7xl mx-auto">
            <Link to="/discover" className="block group">
                <div className="w-full bg-white/40 dark:bg-black/20 hover:bg-white/60 dark:hover:bg-black/30 backdrop-blur-md border border-white/20 dark:border-white/10 hover:border-indigo-500/50 p-6 rounded-2xl transition-all duration-300 shadow-sm hover:shadow-md flex items-center justify-center gap-4 text-left">
                    <div className="p-3 rounded-full bg-indigo-100 text-indigo-600 group-hover:scale-110 transition-all duration-300">
                        <Compass className="w-6 h-6" />
                    </div>
                    <div>
                        <span className="block font-semibold text-base md:text-lg text-foreground/90 group-hover:text-indigo-700 transition-colors">
                            Tourist Spots
                        </span>
                        <span className="text-xs md:text-sm text-muted-foreground">
                            Explore nearby attractions and heritage sites around Tiruchengode
                        </span>
                    </div>
                </div>
            </Link>
        </section>
    )
}
