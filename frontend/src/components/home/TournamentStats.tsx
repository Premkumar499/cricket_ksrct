import { Card, CardContent } from "@/components/ui/card";
import { Users, MapPin } from "lucide-react";
import { useData } from "@/context/data-context";

const defaultStateBreakdown = [
  { state: "Karnataka", count: 47 },
  { state: "Tamil Nadu", count: 41 },
  { state: "Andhra Pradesh", count: 28 },
  { state: "Telangana", count: 13 },
  { state: "Keralam", count: 12 },
  { state: "Puducherry", count: 1 },
];

export default function TournamentStats() {
  const { tournament, teams } = useData();
  const totalTeams = tournament?.total_teams || teams.length || 142;
  const stateBreakdown =
    (tournament?.state_breakdown?.length ?? 0) > 0
      ? (tournament?.state_breakdown ?? defaultStateBreakdown)
      : defaultStateBreakdown;
  const statesCount = tournament?.states_represented || stateBreakdown.length || 6;

  return (
    <section className="px-4 py-6 max-w-7xl mx-auto">
      <Card className="bg-white/40 dark:bg-black/20 backdrop-blur-md border-white/20 dark:border-white/10 rounded-2xl shadow-sm">
        <CardContent className="p-6 space-y-5">
          <div className="flex flex-col md:flex-row items-center justify-center gap-6 md:gap-12 text-center md:text-left">
            <div className="flex items-center gap-4">
              <div className="bg-blue-100 p-3 rounded-full text-blue-600">
                <Users className="w-6 h-6" />
              </div>
              <div>
                <p className="text-2xl font-bold text-blue-900">{totalTeams}</p>
                <p className="text-sm text-slate-600 font-medium">Teams Participating</p>
              </div>
            </div>

            <div className="hidden md:block w-px h-12 bg-slate-300/60 dark:bg-white/15"></div>

            <div className="flex items-center gap-4">
              <div className="bg-amber-100 p-3 rounded-full text-amber-600">
                <MapPin className="w-6 h-6" />
              </div>
              <div>
                <p className="text-2xl font-bold text-blue-900">{statesCount}</p>
                <p className="text-sm text-slate-600 font-medium">States Represented</p>
              </div>
            </div>

            <div className="hidden md:block w-px h-12 bg-slate-300/60 dark:bg-white/15"></div>

            <div className="text-slate-600 italic">
              "Expected to be a landmark event in men's cricket"
            </div>
          </div>

          <div className="pt-4 border-t border-slate-300/50 dark:border-white/10 flex flex-wrap items-center justify-center gap-2">
            {stateBreakdown.map((item: { state: string; count: number }) => (
              <span
                key={item.state}
                className="text-xs px-3 py-1 rounded-full bg-white/60 dark:bg-black/30 border border-slate-200/70 dark:border-white/10 text-slate-700 dark:text-slate-200 font-medium"
              >
                {item.state}: <strong className="text-primary">{item.count}</strong>
              </span>
            ))}
          </div>
        </CardContent>
      </Card>
    </section>
  );
}
