import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Utensils, Clock, MapPin, Leaf, AlertCircle, Navigation } from "lucide-react";
import { useData } from "@/context/DataContext";

const Food = () => {
  const { foodSpots } = useData();
  const officialMeals = foodSpots.filter((f: any) => f.category === "OFFICIAL_MEAL");
  const nearbyPlaces = foodSpots.filter(
    (f: any) => !f.category || f.category === "NEARBY_RESTAURANT"
  );

  return (
    <AppLayout>
      <div className="p-4 space-y-4 pb-20">
        <h1 className="text-2xl font-bold text-foreground flex items-center gap-2">
          <Utensils className="h-6 w-6 text-secondary" />
          Food & Dining
        </h1>

        <Tabs defaultValue="official" className="w-full">
          <TabsList className="w-full grid grid-cols-2 mb-6 h-auto p-1 bg-secondary/5 border border-border/40 backdrop-blur-sm rounded-xl">
            <TabsTrigger
              value="official"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
            >
              Official Meals
            </TabsTrigger>
            <TabsTrigger
              value="nearby"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
            >
              Nearby Places
            </TabsTrigger>
          </TabsList>

          <TabsContent value="official" className="space-y-3">
            <Card className="p-4 bg-orange-500/10 border-orange-500/20 backdrop-blur-sm">
              <h3 className="font-bold text-orange-700 mb-2 flex items-center gap-2">
                <AlertCircle className="h-4 w-4" /> Important Information
              </h3>
              <ul className="text-sm text-foreground/80 space-y-2 list-disc pl-4 text-justify">
                <li>
                  <strong>Provision:</strong> Boarding arrangements have been made on a payment
                  basis.
                </li>
                <li>
                  <strong>Tokens:</strong> Food tokens are to be obtained in advance at the venue.
                </li>
                <li>
                  <strong>Rates:</strong> Charges are fixed at Rs. 100/- for Breakfast, Rs. 150/-
                  for Lunch, and Rs. 100/- for Dinner (Cash only).
                </li>
              </ul>
            </Card>

            {officialMeals.map((meal: any) => (
              <Card
                key={meal.id || meal.name}
                className="glass-card p-4 hover:border-primary/40 transition-colors"
              >
                <div className="flex items-center justify-between mb-2">
                  <h3 className="font-bold text-foreground font-serif">
                    {meal.meal || meal.name}
                  </h3>
                </div>
                <div className="space-y-1 text-sm text-muted-foreground">
                  {meal.time && (
                    <div className="flex items-center gap-2">
                      <Clock className="h-4 w-4 text-primary" />
                      <span>{meal.time}</span>
                    </div>
                  )}
                  <div className="flex items-center gap-2">
                    <MapPin className="h-4 w-4 text-primary" />
                    <span>{meal.venue || meal.distance}</span>
                  </div>
                  {meal.cost && (
                    <div className="flex items-center gap-2 mt-2 pt-2 border-t border-border/40">
                      <span className="font-semibold text-primary">Cost: {meal.cost}</span>
                    </div>
                  )}
                </div>
              </Card>
            ))}

            <Card className="glass-card p-4 border-primary/20 bg-primary/5">
              <h3 className="font-bold text-foreground font-serif mb-2">
                Food & Refreshment Committee
              </h3>
              <p className="text-sm text-foreground/80 mb-3">
                <strong>Incharge:</strong> Dr. Ayyappadasan G (HoD - FT) & Dr. Mugilan D (HoD -
                VLSI)
              </p>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs text-muted-foreground">
                <div>
                  <p className="font-semibold text-foreground mb-1">Faculty Coordinators</p>
                  <ul className="space-y-0.5">
                    <li>1. Dr. Venkatesan T – EEE</li>
                    <li>2. Mr. Jayamani S – ECE</li>
                    <li>3. Mr. Baskar S – VLSI</li>
                    <li>4. Dr. Balasubramani K – FT</li>
                    <li>5. Mr. Kalai Rajan P – FT</li>
                    <li>6. Mr. Ahamed Ibrahim S – FT</li>
                    <li>7. Dr. Nandagopal K R – TXT</li>
                    <li>8. Dr. Tamizharasan D – Maths</li>
                  </ul>
                </div>
                <div>
                  <p className="font-semibold text-foreground mb-1">Staff Members</p>
                  <ul className="space-y-0.5">
                    <li>1. Mr. Manikandan P – Mech</li>
                    <li>2. Mr. Murugesan N – Mech</li>
                    <li>3. Mr. Mohankumar C – Civil</li>
                    <li>4. Mr. Ramasamy P – EEE</li>
                  </ul>
                </div>
              </div>
            </Card>
          </TabsContent>

          <TabsContent value="nearby" className="space-y-3">
            {nearbyPlaces.map((restaurant: any) => (
              <a
                key={restaurant.id}
                href={restaurant.mapLink || "https://maps.google.com"}
                target="_blank"
                rel="noopener noreferrer"
                className="block group"
              >
                <Card className="glass-card p-4 hover:border-secondary/40 transition-colors group-hover:bg-secondary/5">
                  <div className="flex items-start justify-between mb-2">
                    <div>
                      <h3 className="font-bold text-foreground font-serif group-hover:text-primary transition-colors">
                        {restaurant.name}
                      </h3>
                      <p className="text-sm text-muted-foreground">{restaurant.cuisine}</p>
                    </div>
                    <span
                      className={`text-xs px-2 py-0.5 rounded-full border font-medium flex items-center gap-1 ${
                        restaurant.type === "Veg"
                          ? "bg-green-500/10 text-green-700 border-green-500/20"
                          : "bg-red-500/10 text-red-700 border-red-500/20"
                      }`}
                    >
                      <Leaf className="h-3 w-3" />
                      {restaurant.type}
                    </span>
                  </div>
                  <div className="flex items-center justify-between text-sm mt-3">
                    <div className="flex items-center gap-1 text-muted-foreground group-hover:text-foreground transition-colors">
                      <MapPin className="h-4 w-4 text-secondary" />
                      <span>{restaurant.distance}</span>
                    </div>
                    <div className="flex items-center gap-1 text-primary group-hover:text-primary/80 transition-colors font-medium bg-primary/5 px-3 py-1.5 rounded-md">
                      <Navigation className="h-4 w-4" />
                      <span>Open Map</span>
                    </div>
                  </div>
                </Card>
              </a>
            ))}
          </TabsContent>
        </Tabs>
      </div>
    </AppLayout>
  );
};

export default Food;
