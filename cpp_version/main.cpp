#include <iostream>
#include <string>
#include <vector>
#include <fstream>
#include <sstream>
#include <chrono>
#include <thread>
#include <array>
#include <memory>
#include <iomanip>
#include <ctime>
#include <algorithm>

// ANSI Colors
const std::string RED = "\033[0;31m";
const std::string GREEN = "\033[0;32m";
const std::string YELLOW = "\033[1;33m";
const std::string BLUE = "\033[0;34m";
const std::string PURPLE = "\033[0;35m";
const std::string CYAN = "\033[0;36m";
const std::string WHITE = "\033[1;37m";
const std::string BOLD = "\033[1m";
const std::string NC = "\033[0m";
const std::string BG_RED = "\033[41m";

// Symbols
const std::string CHECK_MARK = "✅";
const std::string CROSS_MARK = "❌";
const std::string WARNING_SIGN = "⚠️";
const std::string INFO_SIGN = "ℹ️";
const std::string SECURITY_SHIELD = "🛡️";
const std::string DANGER_SIGN = "🚨";

// Global Output File
std::string OUTPUT_FILE;
std::ofstream report_file;

// Helper function to execute shell commands and get output
std::string exec(const char* cmd) {
    std::array<char, 128> buffer;
    std::string result;
    std::unique_ptr<FILE, decltype(&pclose)> pipe(popen(cmd, "r"), pclose);
    if (!pipe) {
        throw std::runtime_error("popen() failed!");
    }
    while (fgets(buffer.data(), buffer.size(), pipe.get()) != nullptr) {
        result += buffer.data();
    }
    return result;
}

// Helper for string replacement
std::string replace_all(std::string str, const std::string& from, const std::string& to) {
    size_t start_pos = 0;
    while((start_pos = str.find(from, start_pos)) != std::string::npos) {
        str.replace(start_pos, from.length(), to);
        start_pos += to.length();
    }
    return str;
}

// Animation function
void animate_intro(const std::string& text, double delay_sec = 0.03) {
    for (char c : text) {
        std::cout << c << std::flush;
        std::this_thread::sleep_for(std::chrono::duration<double>(delay_sec));
    }
    std::cout << std::endl;
}

void show_animated_banner() {
    std::cout << std::endl;
    
    // FOR
    std::cout << CYAN << BOLD << std::endl;
    std::cout << "  ______ ____  _____" << std::endl;
    std::cout << " |  ____/ __ \\|  __ \\" << std::endl;
    std::cout << " | |__ | |  | | |__) |" << std::endl;
    std::cout << " |  __|| |  | |  _  /" << std::endl;
    std::cout << " | |   | |__| | | \\ \\" << std::endl;
    std::cout << " |_|    \\____/|_|  \\_\\" << std::endl;
    std::cout << NC;
    std::this_thread::sleep_for(std::chrono::milliseconds(100));

    // THE
    std::cout << PURPLE << BOLD << std::endl;
    std::cout << "   _______ _    _ ______" << std::endl;
    std::cout << "  |__   __| |  | |  ____|" << std::endl;
    std::cout << "     | |  | |__| | |__" << std::endl;
    std::cout << "     | |  |  __  |  __|" << std::endl;
    std::cout << "     | |  | |  | | |____" << std::endl;
    std::cout << "     |_|  |_|  |_|______|" << std::endl;
    std::cout << NC;
    std::this_thread::sleep_for(std::chrono::milliseconds(100));

    // RECORD
    std::cout << YELLOW << BOLD << std::endl;
    std::cout << "   _____  ______ _____ ____  _____  _____" << std::endl;
    std::cout << "  |  __ \\|  ____/ ____/ __ \\|  __ \\|  __ \\" << std::endl;
    std::cout << "  | |__) | |__ | |   | |  | | |__) | |  | |" << std::endl;
    std::cout << "  |  _  /|  __|| |   | |  | |  _  /| |  | |" << std::endl;
    std::cout << "  | | \\ \\| |___| |___| |__| | | \\ \\| |__| |" << std::endl;
    std::cout << "  |_|  \\_\\______\\_____\\____/|_|  \\_\\_____/" << std::endl;
    std::cout << NC;
    std::this_thread::sleep_for(std::chrono::milliseconds(100));
    
    std::cout << std::endl;
    // Retro Green Subtitle
    animate_intro(GREEN + "                      Because I'm too lazy to dig                           " + NC, 0.02);
    std::cout << WHITE << "                                      @synt4x and Gemini" << NC << std::endl;
    std::cout << std::endl;
    
    // Animated loading dots
    std::cout << GREEN << BOLD << "Initializing" << std::flush;
    for (int i = 0; i < 3; ++i) {
        std::cout << "." << std::flush;
        std::this_thread::sleep_for(std::chrono::milliseconds(300));
    }
    std::cout << " Ready!" << NC << std::endl;
    std::this_thread::sleep_for(std::chrono::milliseconds(500));
}

void print_header(const std::string& text) {
    std::cout << std::endl;
    std::cout << BOLD << CYAN << "╔══════════════════════════════════════════════════════════════╗" << NC << std::endl;
    std::cout << BOLD << CYAN << "║" << NC << " " << WHITE << text << NC << " " << CYAN << "║" << NC << std::endl;
    std::cout << BOLD << CYAN << "╚══════════════════════════════════════════════════════════════╝" << NC << std::endl;
    std::cout << std::endl;
}

void print_section(const std::string& text) {
    std::cout << std::endl;
    std::cout << BOLD << BLUE << "▶ " << text << NC << std::endl;
    std::cout << BLUE << "────────────────────────────────────────────────────────────" << NC << std::endl;
}

void print_success(const std::string& text) {
    std::cout << GREEN << CHECK_MARK << " " << text << NC << std::endl;
}

void print_warning(const std::string& text) {
    std::cout << YELLOW << WARNING_SIGN << " " << text << NC << std::endl;
}

void print_error(const std::string& text) {
    std::cout << RED << CROSS_MARK << " " << text << NC << std::endl;
}

void print_critical(const std::string& text) {
    std::cout << BG_RED << WHITE << DANGER_SIGN << " CRITICAL: " << text << " " << DANGER_SIGN << NC << std::endl;
}

void print_security_issue(const std::string& text) {
    std::cout << RED << SECURITY_SHIELD << " SECURITY ISSUE: " << text << NC << std::endl;
}

void print_info(const std::string& text) {
    std::cout << CYAN << INFO_SIGN << " " << text << NC << std::endl;
}

void print_record(const std::string& record) {
    std::cout << WHITE << "   Record: " << NC << record << std::endl;
}

// Analysis Functions
void analyze_txt_records(const std::string& txt_records) {
    if (txt_records.find("v=spf1") != std::string::npos) {
        print_success("SPF record found");
        
        // Extract SPF record (basic extraction, assumes one per line or just grep logic)
        std::stringstream ss(txt_records);
        std::string line;
        while (std::getline(ss, line)) {
            if (line.find("v=spf1") != std::string::npos) {
                std::string highlighted = line;
                if (highlighted.find("-all") != std::string::npos) highlighted = replace_all(highlighted, "-all", GREEN + "-all" + NC);
                else if (highlighted.find("~all") != std::string::npos) highlighted = replace_all(highlighted, "~all", YELLOW + "~all" + NC);
                else if (highlighted.find("?all") != std::string::npos) highlighted = replace_all(highlighted, "?all", RED + "?all" + NC);
                else if (highlighted.find("+all") != std::string::npos) highlighted = replace_all(highlighted, "+all", BG_RED + "+all" + NC);
                
                print_record(highlighted);
                
                if (line.find("~all") != std::string::npos || line.find("?all") != std::string::npos) {
                    print_warning("SPF policy is not strict (softfail/neutral)");
                } else if (line.find("-all") != std::string::npos) {
                    print_success("SPF policy is strict (hardfail)");
                } else {
                    print_security_issue("SPF record missing enforcement policy");
                }
            }
        }
    } else {
        print_security_issue("No SPF record found - Email spoofing possible");
    }
    
    if (txt_records.find("password") != std::string::npos || 
        txt_records.find("key") != std::string::npos || 
        txt_records.find("secret") != std::string::npos || 
        txt_records.find("token") != std::string::npos) {
        print_critical("Potential sensitive information in TXT records!");
    }
}

void analyze_mx_records(const std::string& mx_records) {
    if (!mx_records.empty()) {
        print_success("Mail servers configured");
        print_record(mx_records);
        
        // Count lines
        size_t count = 0;
        std::stringstream ss(mx_records);
        std::string line;
        while (std::getline(ss, line)) count++;
        
        if (count == 1) {
            print_warning("Single MX record - No redundancy");
        }
    }
}

void analyze_ip_records(const std::string& ip_records, const std::string& type) {
    // Basic private IP check
    if (ip_records.find("10.") == 0 || ip_records.find("192.168.") == 0 || ip_records.find("172.") == 0) {
         print_security_issue("Private IP addresses exposed in " + type + " records");
    }
    
    size_t count = 0;
    std::stringstream ss(ip_records);
    std::string line;
    while (std::getline(ss, line)) count++;
    
    if (count > 1) {
        print_success("Multiple IPs found - Load balancing/redundancy detected");
    }
}

void analyze_caa_records(const std::string& caa_records) {
    if (!caa_records.empty()) {
        print_success("CAA records found - Certificate authority restrictions in place");
        print_record(caa_records);
        
        if (caa_records.find("letsencrypt") != std::string::npos) print_info("Let's Encrypt authorized");
        if (caa_records.find("digicert") != std::string::npos || caa_records.find("symantec") != std::string::npos) print_info("Commercial CA authorized");
    }
}

void run_dig(const std::string& domain, const std::string& record_type, const std::string& description, bool is_security_critical = false) {
    print_section("Analyzing " + record_type + " Records");
    
    report_file << "## 📊 " << record_type << " Records" << std::endl << std::endl;
    report_file << "**Description:** " << description << std::endl << std::endl;
    
    std::string cmd_short = "dig " + domain + " " + record_type + " +short 2>/dev/null";
    std::string result = exec(cmd_short.c_str());
    
    // Trim result
    if (!result.empty() && result.back() == '\n') result.pop_back();

    if (!result.empty()) {
        print_success("Found " + record_type + " records");
        report_file << "### ✅ Records Found" << std::endl << std::endl;
        report_file << "```dns" << std::endl << result << std::endl << "```" << std::endl;
        
        if (record_type == "TXT") analyze_txt_records(result);
        else if (record_type == "MX") analyze_mx_records(result);
        else if (record_type == "A" || record_type == "AAAA") analyze_ip_records(result, record_type);
        else if (record_type == "CAA") analyze_caa_records(result);
        
    } else {
        if (is_security_critical) print_critical("No " + record_type + " records found - Security Risk!");
        else print_warning("No " + record_type + " records found");
        
        report_file << "### ❌ No Records Found" << std::endl << std::endl;
        report_file << "> **Status:** No " << record_type << " records discovered" << std::endl;
        
        if (record_type == "CAA") {
            print_security_issue("Missing CAA records - Certificate authority not restricted!");
            report_file << std::endl << "**🚨 Security Impact:** Without CAA records, any Certificate Authority can issue certificates for this domain!" << std::endl;
        }
    }
    
    report_file << std::endl << "---" << std::endl << std::endl;
}

void check_security_records(const std::string& domain) {
    print_header("EMAIL SECURITY ANALYSIS");
    report_file << "## 🛡️ Email Security Configuration" << std::endl << std::endl;
    
    // SPF Analysis
    print_section("SPF (Sender Policy Framework) Analysis");
    report_file << "### 📧 SPF Records" << std::endl << "```dns" << std::endl;
    
    std::string spf_cmd = "dig " + domain + " TXT +short 2>/dev/null | grep \"v=spf1\"";
    std::string spf_records = exec(spf_cmd.c_str());
    if (!spf_records.empty() && spf_records.back() == '\n') spf_records.pop_back();
    
    if (!spf_records.empty()) {
        report_file << spf_records << std::endl;
        print_success("SPF record found");
        
        std::string highlighted = spf_records;
        if (highlighted.find("-all") != std::string::npos) highlighted = replace_all(highlighted, "-all", GREEN + "-all" + NC);
        else if (highlighted.find("~all") != std::string::npos) highlighted = replace_all(highlighted, "~all", YELLOW + "~all" + NC);
        else if (highlighted.find("?all") != std::string::npos) highlighted = replace_all(highlighted, "?all", RED + "?all" + NC);
        
        print_record(highlighted);
        
        if (spf_records.find("-all") != std::string::npos) {
            print_success("SPF configured with strict policy (-all)");
            report_file << "```" << std::endl << "**✅ Security Status:** GOOD - Strict SPF policy" << std::endl;
        } else if (spf_records.find("~all") != std::string::npos) {
            print_warning("SPF configured with soft fail (~all)");
            report_file << "```" << std::endl << "**⚠️ Security Status:** MODERATE - Soft fail policy" << std::endl;
        } else {
            print_security_issue("SPF record exists but lacks proper enforcement");
            report_file << "```" << std::endl << "**❌ Security Status:** WEAK - No enforcement mechanism" << std::endl;
        }
    } else {
        print_critical("No SPF record found - Email spoofing possible!");
        report_file << "No SPF records found" << std::endl << "```" << std::endl << "**🚨 Security Status:** CRITICAL - No SPF protection" << std::endl;
    }
    report_file << std::endl;
    
    // DMARC Analysis
    print_section("DMARC (Domain-based Message Authentication) Analysis");
    report_file << "### 🔒 DMARC Records" << std::endl << "```dns" << std::endl;
    
    std::string dmarc_cmd = "dig _dmarc." + domain + " TXT +short 2>/dev/null";
    std::string dmarc_records = exec(dmarc_cmd.c_str());
    if (!dmarc_records.empty() && dmarc_records.back() == '\n') dmarc_records.pop_back();
    
    if (!dmarc_records.empty()) {
        report_file << dmarc_records << std::endl;
        print_success("DMARC record found");
        
        std::string highlighted = dmarc_records;
        if (highlighted.find("p=reject") != std::string::npos) highlighted = replace_all(highlighted, "p=reject", GREEN + "p=reject" + NC);
        else if (highlighted.find("p=quarantine") != std::string::npos) highlighted = replace_all(highlighted, "p=quarantine", YELLOW + "p=quarantine" + NC);
        else if (highlighted.find("p=none") != std::string::npos) highlighted = replace_all(highlighted, "p=none", RED + "p=none" + NC);
        
        print_record(highlighted);
        
        if (dmarc_records.find("p=reject") != std::string::npos) {
            print_success("DMARC configured with strict policy (reject)");
            report_file << "```" << std::endl << "**✅ Security Status:** EXCELLENT - Reject policy" << std::endl;
        } else if (dmarc_records.find("p=quarantine") != std::string::npos) {
            print_success("DMARC configured with quarantine policy");
            report_file << "```" << std::endl << "**✅ Security Status:** GOOD - Quarantine policy" << std::endl;
        } else if (dmarc_records.find("p=none") != std::string::npos) {
            print_warning("DMARC in monitoring mode only (p=none)");
            report_file << "```" << std::endl << "**⚠️ Security Status:** MONITORING - No enforcement" << std::endl;
        }
    } else {
        print_critical("No DMARC record found - Advanced email attacks possible!");
        report_file << "No DMARC records found" << std::endl << "```" << std::endl << "**🚨 Security Status:** CRITICAL - No DMARC protection" << std::endl;
    }
    report_file << std::endl;
    
    // DKIM Analysis
    print_section("DKIM Analysis");
    report_file << "### 🔑 DKIM Records" << std::endl << "Checking common DKIM selectors..." << std::endl << "```dns" << std::endl;
    
    bool dkim_found = false;
    std::vector<std::string> selectors = {"default", "google", "k1", "s1", "s2", "selector1", "selector2", "dkim"};
    
    for (const auto& selector : selectors) {
        std::string cmd = "dig " + selector + "._domainkey." + domain + " TXT +short 2>/dev/null";
        std::string result = exec(cmd.c_str());
        if (!result.empty() && result.back() == '\n') result.pop_back();
        
        if (!result.empty()) {
            report_file << selector << "._domainkey." << domain << ": " << result << std::endl;
            print_success("DKIM selector found: " + selector);
            dkim_found = true;
        }
    }
    
    if (dkim_found) {
        report_file << std::endl << "```" << std::endl << "**✅ Security Status:** GOOD - DKIM records found" << std::endl;
    } else {
        print_warning("No common DKIM selectors found");
        report_file << "No common DKIM selectors found" << std::endl << "```" << std::endl << "**⚠️ Security Status:** UNKNOWN - No common DKIM selectors found" << std::endl;
    }
}

int main(int argc, char* argv[]) {
    if (argc < 2) {
        print_error("Usage: ./fortherecord <domain> [ip_range_start] [ip_range_end]");
        print_error("Example: ./fortherecord example.com");
        return 1;
    }
    
    std::string domain = argv[1];
    
    // Generate filename
    auto t = std::time(nullptr);
    auto tm = *std::localtime(&t);
    std::stringstream ss;
    ss << "dns_enum_" << replace_all(domain, ".", "_") << "_" << std::put_time(&tm, "%Y%m%d_%H%M%S") << ".md";
    OUTPUT_FILE = ss.str();
    
    show_animated_banner();
    
    print_info("Target Domain: " + BOLD + domain + NC);
    print_info("Output File: " + BOLD + OUTPUT_FILE + NC);
    
    char time_str[100];
    std::strftime(time_str, sizeof(time_str), "%c", &tm);
    print_info("Analysis Started: " + BOLD + std::string(time_str) + NC);
    
    // Open report file
    report_file.open(OUTPUT_FILE);
    report_file << "# 🔍 DNS Security Analysis Report" << std::endl << std::endl;
    report_file << "## 📋 Executive Summary" << std::endl << std::endl;
    report_file << "| Field | Value |" << std::endl << "|-------|-------|" << std::endl;
    report_file << "| **Target Domain** | `" << domain << "` |" << std::endl;
    report_file << "| **Analysis Date** | " << time_str << " |" << std::endl;
    report_file << "| **Analyst** | ForTheRecord DNS Analyzer |" << std::endl;
    report_file << "| **Scope** | DNS Records & Security Configuration |" << std::endl << std::endl << "---" << std::endl << std::endl;
    
    print_header("STARTING DNS ENUMERATION");
    
    run_dig(domain, "A", "IPv4 Address", true);
    run_dig(domain, "AAAA", "IPv6 Address");
    run_dig(domain, "MX", "Mail Exchange Records", true);
    run_dig(domain, "TXT", "Text Records (SPF, Verification)", true);
    run_dig(domain, "NS", "Name Servers");
    run_dig(domain, "SOA", "Start of Authority");
    run_dig(domain, "CAA", "Certificate Authority Authorization", true);
    
    check_security_records(domain);
    
    print_header("ANALYSIS COMPLETE");
    print_success("Report saved to: " + OUTPUT_FILE);
    std::cout << std::endl;
    
    report_file.close();
    
    return 0;
}
