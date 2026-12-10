import { Link } from "react-router-dom";
import { Facebook, Twitter, Instagram, Youtube, Mail, Phone, MapPin } from "lucide-react";

const Footer = () => {
  return (
    <footer className="relative shrink-0 bg-blue-900 text-white pt-5 pb-4 sm:pt-14 sm:pb-8 overflow-hidden">
      {/* Background Image Overlay */}
      <div className="absolute inset-0 opacity-10">
        <img 
          src="/images/footer_bg.png" 
          alt="Background" 
          loading="lazy"
          decoding="async"
          className="w-full h-full object-cover"
        />
      </div>

      <div className="max-w-7xl mx-auto px-4 relative z-10">
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-8 mb-4 sm:mb-10">
          {/* Logo & Description */}
          <div className="col-span-2 lg:col-span-1">
            <div className="flex items-center gap-2 mb-2 sm:mb-4">
              <img src="/logos/anna.png" alt="Anna University" className="h-7 sm:h-12 w-auto bg-white rounded-full p-0.5 sm:p-1" />
              <img src="/logos/ksrct_logo.webp" alt="KSRCT" loading="lazy" className="h-7 sm:h-12 w-auto bg-white rounded-full p-0.5 sm:p-1" />
            </div>
            <h3 className="text-sm sm:text-xl font-bold mb-1 sm:mb-3">South Zone Inter-University Men's Cricket Tournament 2026-27</h3>
            <p className="text-blue-200 text-[11px] sm:text-sm leading-snug sm:leading-relaxed">
              Organized by Anna University, Chennai and hosted by K.S. Rangasamy College of Technology, Tiruchengode.
            </p>
          </div>

          {/* Quick Links */}
          <div>
            <h4 className="text-xs sm:text-lg font-semibold mb-1.5 sm:mb-4 text-yellow-400">Quick Links</h4>
            <ul className="space-y-1 sm:space-y-2 text-[11px] sm:text-sm">
              <li><Link to="/schedule" className="text-blue-200 transition-colors">Match Schedule</Link></li>
              <li><Link to="/results" className="text-blue-200 transition-colors">Results</Link></li>
              <li><Link to="/teams" className="text-blue-200 transition-colors">Participating Teams</Link></li>
              <li><Link to="/gallery" className="text-blue-200 transition-colors">Photo Gallery</Link></li>
              <li><Link to="/committee" className="text-blue-200 transition-colors">Organizing Committee</Link></li>
            </ul>
          </div>

          {/* Contact Info */}
          <div>
            <h4 className="text-xs sm:text-lg font-semibold mb-1.5 sm:mb-4 text-yellow-400">Contact Us</h4>
            <ul className="space-y-1.5 sm:space-y-4">
              <li className="flex items-start gap-1.5 sm:gap-3">
                <MapPin className="h-3.5 w-3.5 sm:h-5 sm:w-5 text-blue-400 mt-0.5 flex-shrink-0" />
                <span className="text-blue-200 text-[11px] sm:text-sm leading-snug">
                  K.S. Rangasamy College of Technology, Tiruchengode - 637 215.
                </span>
              </li>
              <li className="flex items-center gap-1.5 sm:gap-3">
                <Phone className="h-3.5 w-3.5 sm:h-5 sm:w-5 text-blue-400 flex-shrink-0" />
                <span className="text-blue-200 text-[11px] sm:text-sm">+91 4288 274741</span>
              </li>
              <li className="flex items-center gap-1.5 sm:gap-3">
                <Mail className="h-3.5 w-3.5 sm:h-5 sm:w-5 text-blue-400 flex-shrink-0" />
                <span className="text-blue-200 text-[11px] sm:text-sm break-all">principal@ksrct.ac.in</span>
              </li>
            </ul>
          </div>

          {/* Connect */}
          <div className="col-span-2 lg:col-span-1 flex items-center justify-between lg:block pt-1 lg:pt-0">
            <h4 className="text-xs sm:text-lg font-semibold mb-0 lg:mb-4 text-yellow-400">Connect With Us</h4>
            <div className="flex gap-2.5 sm:gap-4">
              <a href="#" className="bg-blue-800 p-1.5 sm:p-2 rounded-full transition-colors">
                <Facebook className="h-3.5 w-3.5 sm:h-5 sm:w-5" />
              </a>
              <a href="#" className="bg-blue-800 p-1.5 sm:p-2 rounded-full transition-colors">
                <Twitter className="h-3.5 w-3.5 sm:h-5 sm:w-5" />
              </a>
              <a href="#" className="bg-blue-800 p-1.5 sm:p-2 rounded-full transition-colors">
                <Instagram className="h-3.5 w-3.5 sm:h-5 sm:w-5" />
              </a>
              <a href="#" className="bg-blue-800 p-1.5 sm:p-2 rounded-full transition-colors">
                <Youtube className="h-3.5 w-3.5 sm:h-5 sm:w-5" />
              </a>
            </div>
          </div>
        </div>

        <div className="border-t border-blue-800 pt-3 sm:pt-8 flex flex-col md:flex-row justify-between items-center gap-1.5 sm:gap-4">
          <p className="text-blue-300 text-[11px] sm:text-sm text-center md:text-left">
            © 2027 South Zone Cricket Tournament. All rights reserved.
          </p>
          <div className="flex gap-4 sm:gap-6 text-[11px] sm:text-sm text-blue-300">
            <Link to="/privacy-policy" className="">Privacy Policy</Link>
            <Link to="/terms" className="">Terms of Service</Link>
          </div>
        </div>
      </div>
    </footer>
  );
};

export default Footer;
