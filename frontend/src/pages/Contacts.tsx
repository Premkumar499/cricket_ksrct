import AppLayout from "@/components/layout/AppLayout";
import ContactCard from "@/components/common/ContactCard";
import { Phone } from "lucide-react";

const organizingCommittee = [
  {
    name: "Dr. B. Balakumaran",
    role: "Organizing Secretary (Secretary, Anna University Sports Board)",
    phone: "94440 36313, 83001 69313",
    email: "ausb@annauniv.edu, secretaryausb@annauniv.edu",
  },
  {
    name: "Dr. A. Karthik",
    role: "Accommodation Committee (Hostel Stay & Bedding)",
    phone: "97891 11450",
  },
  {
    name: "Mr. P.R. Abhinav",
    role: "Accommodation Committee (Hostel Stay & Bedding)",
    phone: "95979 57721",
  },
  {
    name: "Mr. K. Saravanan",
    role: "Accommodation Committee (Hostel Stay & Bedding)",
    phone: "98948 87631",
  },
  {
    name: "Mr. M.R. Sibi",
    role: "Transport Committee (Pick-up from Railway Station/Bus Stand)",
    phone: "99949 20190",
  },
  {
    name: "Mr. D. Dhanasekaran",
    role: "Transport Committee (Pick-up from Railway Station/Bus Stand)",
    phone: "96986 91234",
  },
];

const supportServices = [
  {
    name: "Dr. K. Anitha",
    role: "Medical Officer",
    phone: "+91 98765 00010",
  },
  {
    name: "Campus Ambulance",
    role: "24/7 Emergency",
    phone: "+91 98765 00011",
  },
  {
    name: "Campus Security",
    role: "Security Desk",
    phone: "+91 98765 00012",
  },
  {
    name: "Help Desk",
    role: "General Enquiries",
    phone: "+91 98765 00013",
  },
];

const Contacts = () => {
  return (
    <AppLayout>
      <div className="p-4 space-y-6">
        <h1 className="text-2xl font-bold text-foreground flex items-center gap-2">
          <Phone className="h-6 w-6 text-primary" />
          Contact Directory
        </h1>

        <div>
          <h2 className="text-lg font-bold text-foreground mb-4 font-serif">Official WhatsApp Group</h2>
          <div className="glass-card p-4 border-emerald-500/30 bg-emerald-500/5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
              <p className="font-semibold text-foreground">SZIU Cricket Men 2026–27 Official Group</p>
              <p className="text-xs text-muted-foreground">For daily venue updates, fixtures & official announcements</p>
            </div>
            <a
              href="https://chat.whatsapp.com/HEJ7diAJAc12i0IzdfeCm7?s=cl&p=a&iam=2"
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center justify-center px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm font-medium transition-colors"
            >
              Join WhatsApp Group
            </a>
          </div>
        </div>

        <div>
          <h2 className="text-base sm:text-lg font-bold text-foreground mb-2.5 sm:mb-4 font-serif">Organizing Committee</h2>
          <div className="grid grid-cols-2 lg:grid-cols-3 gap-2.5 sm:gap-3">
            {organizingCommittee.map((contact) => (
              <div key={contact.phone} className="glass-card p-2.5 sm:p-4 transition-colors">
                <ContactCard contact={contact} />
              </div>
            ))}
          </div>
        </div>

        <div>
          <h2 className="text-base sm:text-lg font-bold text-foreground mb-2.5 sm:mb-4 font-serif">Support Services</h2>
          <div className="grid grid-cols-2 lg:grid-cols-3 gap-2.5 sm:gap-3">
            {supportServices.map((contact) => (
              <div key={contact.phone} className="glass-card p-2.5 sm:p-4 transition-colors">
                <ContactCard contact={contact} />
              </div>
            ))}
          </div>
        </div>
      </div>
    </AppLayout>
  );
};

export default Contacts;
