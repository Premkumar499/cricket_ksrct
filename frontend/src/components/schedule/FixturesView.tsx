import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { FileText } from "lucide-react";
import { TEAM_POOLS } from "@/data/teamsData";
import { useData } from "@/context/DataContext";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";

const PoolTeamList = ({
  poolName,
  teams,
  startIndex,
}: {
  poolName: string;
  teams: string[];
  startIndex: number;
}) => {
  return (
    <Card className="glass-card border-border/50 shadow-sm">
      <CardHeader className="pb-3 border-b border-border/50 bg-primary/5">
        <div className="flex justify-between items-center">
          <CardTitle className="text-xl font-bold text-primary">POOL - {poolName}</CardTitle>
          <Badge variant="outline" className="bg-background/50">
            {teams.length} Teams
          </Badge>
        </div>
      </CardHeader>
      <CardContent className="pt-4">
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          {teams.map((team, index) => (
            <div
              key={`${poolName}-${index}`}
              className="flex items-center gap-3 p-3 rounded-lg bg-card/60 border border-border/50 hover:bg-primary/5 transition-colors"
            >
              <span className="flex items-center justify-center min-w-[1.5rem] h-6 rounded-full bg-secondary/10 text-secondary font-bold text-xs font-mono px-1">
                {startIndex + index}
              </span>
              <span className="font-medium text-sm text-foreground/90">{team}</span>
            </div>
          ))}
        </div>
      </CardContent>
    </Card>
  );
};

const FixturesView = () => {
  const { teams } = useData();

  const getPoolTeams = (letter: string) => {
    const fromApi = teams
      .filter((t: any) => t.pool === letter || t.pool === `Pool ${letter}`)
      .map((t: any) => t.name);
    if (fromApi.length > 0) return fromApi;
    return Object.entries(TEAM_POOLS)
      .filter(([, pool]) => pool === `Pool ${letter}`)
      .map(([name]) => name);
  };

  const poolATeams = getPoolTeams("A");
  const poolBTeams = getPoolTeams("B");
  const poolCTeams = getPoolTeams("C");
  const poolDTeams = getPoolTeams("D");

  return (
    <div className="space-y-6 animate-in fade-in duration-500 pb-20">
      <Accordion type="single" collapsible className="w-full">
        <AccordionItem value="rules" className="border-border/50">
          <AccordionTrigger className="hover:no-underline py-2">
            <div className="flex items-center gap-2 text-primary">
              <FileText className="h-4 w-4" />
              <span className="font-semibold">Important Rules</span>
            </div>
          </AccordionTrigger>
          <AccordionContent>
            <div className="space-y-4 text-sm text-foreground/80 leading-relaxed p-1">
              <div className="p-3 bg-primary/5 rounded-lg border border-primary/10">
                <p className="font-medium text-primary">
                  Matches are conducted strictly as per AIU (Association of Indian Universities)
                  cricket rules.
                </p>
              </div>

              <div className="space-y-2">
                <strong className="text-foreground block border-b border-border/50 pb-1">
                  Match Format & Overs
                </strong>
                <ul className="list-disc pl-5 space-y-1 marker:text-primary">
                  <li>
                    Up to Pre-Quarter Finals:{" "}
                    <span className="font-semibold text-foreground">20 overs</span>
                  </li>
                  <li>
                    Quarter Finals: <span className="font-semibold text-foreground">30 overs</span>
                  </li>
                  <li>
                    Semi-Finals and Final:{" "}
                    <span className="font-semibold text-foreground">50 overs</span>
                  </li>
                </ul>
              </div>
            </div>
          </AccordionContent>
        </AccordionItem>
      </Accordion>
      <PoolTeamList poolName="A" teams={poolATeams} startIndex={1} />
      <PoolTeamList poolName="B" teams={poolBTeams} startIndex={1 + poolATeams.length} />
      <PoolTeamList
        poolName="C"
        teams={poolCTeams}
        startIndex={1 + poolATeams.length + poolBTeams.length}
      />
      <PoolTeamList
        poolName="D"
        teams={poolDTeams}
        startIndex={1 + poolATeams.length + poolBTeams.length + poolCTeams.length}
      />
    </div>
  );
};

export default FixturesView;
