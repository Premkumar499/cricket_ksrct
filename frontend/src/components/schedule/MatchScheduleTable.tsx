import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Card, CardHeader, CardTitle, CardContent } from "@/components/ui/card";
import { cn } from "@/lib/utils";
import { useData } from "@/context/DataContext";

const MatchCell = ({ match, className }: { match?: any; className?: string }) => {
  const isClickable = Boolean(match);
  const mNum = match?.matchNumber ?? match?.id;

  const handleClick = () => {
    if (match) {
      const event = new CustomEvent("scrollToMatch", {
        detail: { matchId: mNum },
      });
      window.dispatchEvent(event);
    }
  };

  return (
    <TableCell
      onClick={handleClick}
      className={cn(
        "text-center",
        isClickable && "cursor-pointer hover:bg-primary/10 text-primary font-bold transition-colors",
        !isClickable && "text-muted-foreground",
        className
      )}
    >
      {match ? (
        match.stage ? (
          <div className="leading-tight">
            <div>{match.stage}</div>
            <div>{mNum}</div>
          </div>
        ) : (
          mNum
        )
      ) : (
        "—"
      )}
    </TableCell>
  );
};

const MatchScheduleTable = () => {
  const { matches: allMatches } = useData();
  const dates = Array.from(new Set(allMatches.map((m) => m.date)));
  const sessions = ["Morning", "Afternoon"] as const;

  const rows = dates
    .flatMap((date) =>
      sessions.map((session) => ({
        date,
        session,
        matches: allMatches.filter((m) => m.date === date && m.session === session),
      }))
    )
    .filter((r) => r.matches.length > 0);

  const maxCols = Math.max(...rows.map((r) => r.matches.length), 1);

  return (
    <Card className="glass-card border-border/50 shadow-sm overflow-hidden mb-6">
      <CardHeader className="bg-primary/5 pb-4 border-b border-border/50">
        <CardTitle className="text-lg font-bold text-primary">Match Schedule Matrix</CardTitle>
      </CardHeader>
      <CardContent className="p-0">
        <div className="overflow-x-auto">
          <Table>
            <TableHeader>
              <TableRow className="bg-muted/50 hover:bg-muted/50">
                <TableHead className="hf-cell min-w-[110px] font-bold text-primary">
                  Dates
                </TableHead>
                <TableHead className="hf-cell font-bold text-primary">Session</TableHead>
                {Array.from({ length: maxCols }, (_, idx) => (
                  <TableHead key={idx} className="hf-cell text-center font-bold text-foreground">
                    M{idx + 1}
                  </TableHead>
                ))}
              </TableRow>
            </TableHeader>
            <TableBody>
              {rows.map((row) => (
                <TableRow key={`${row.date}-${row.session}`}>
                  <TableCell className="font-bold bg-muted/20 whitespace-nowrap">
                    {row.date}
                  </TableCell>
                  <TableCell>{row.session === "Morning" ? "FN" : "AN"}</TableCell>
                  {Array.from({ length: maxCols }, (_, idx) => (
                    <MatchCell key={idx} match={row.matches[idx]} />
                  ))}
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      </CardContent>
    </Card>
  );
};

export default MatchScheduleTable;
