// =============================================================================
// Dereross Browser — deeos_shield.cc
// DEEOS Shield: блокування RU-доменів, пропагандистського контенту,
// ворожих трекерів і фішингових сайтів.
// =============================================================================

#include "deeos/shield/deeos_shield.h"

#include <fstream>
#include <sstream>

#include "base/files/file_path.h"
#include "base/logging.h"
#include "base/strings/string_util.h"
#include "content/public/browser/browser_thread.h"

namespace deeos {

DEEOSShield::DEEOSShield() : enabled_(false) {}
DEEOSShield::~DEEOSShield() = default;

void DEEOSShield::Enable() {
  enabled_ = true;
  LOG(INFO) << "[DEEOS Shield] Активовано. Категорій: " << blocklists_.size();
}

void DEEOSShield::Disable() {
  enabled_ = false;
  LOG(INFO) << "[DEEOS Shield] Вимкнено";
}

void DEEOSShield::LoadBlocklists() {
  LoadListFromFile("ru_propaganda", GetBuiltinRUDomains());
  LoadListFromFile("trackers",      GetBuiltinTrackers());
  LoadListFromFile("phishing",      GetBuiltinPhishingList());

  LOG(INFO) << "[DEEOS Shield] Завантажено " << total_blocked_domains_
            << " доменів у " << blocklists_.size() << " категоріях";
}

void DEEOSShield::LoadListFromFile(const std::string& category,
                                    const std::vector<std::string>& domains) {
  auto& list = blocklists_[category];
  for (const auto& domain : domains) {
    if (!domain.empty() && domain[0] != '#') {
      list.insert(base::ToLowerASCII(domain));
      total_blocked_domains_++;
    }
  }
}

DEEOSShield::BlockResult DEEOSShield::ShouldBlockRequest(const GURL& url) {
  if (!enabled_) return BlockResult::kAllow;

  std::string host = url.host();
  if (host.empty()) return BlockResult::kAllow;

  for (const auto& [category, domains] : blocklists_) {
    if (IsInBlocklist(host, domains)) {
      LogBlock(url, category);
      return BlockResult::kBlock;
    }
  }

  return BlockResult::kAllow;
}

bool DEEOSShield::IsInBlocklist(
    const std::string& host,
    const std::unordered_set<std::string>& list) {
  std::string check_host = base::ToLowerASCII(host);

  while (!check_host.empty()) {
    if (list.count(check_host)) return true;
    auto dot_pos = check_host.find('.');
    if (dot_pos == std::string::npos) break;
    check_host = check_host.substr(dot_pos + 1);
  }

  return false;
}

void DEEOSShield::LogBlock(const GURL& url, const std::string& category) {
  blocked_count_++;
  VLOG(1) << "[DEEOS Shield] Заблоковано [" << category << "]: " << url.host();
}

std::vector<std::string> DEEOSShield::GetBuiltinRUDomains() {
  return {
    "rt.com", "rt.ru",
    "russia-1.ru",
    "vesti.ru",
    "ria.ru", "ria-novosti.ru",
    "tass.ru", "tass.com",
    "1tv.ru",
    "ntv.ru",
    "sputnik.ru", "sputniknews.com",
    "rg.ru",
    "rossiyskayagazeta.ru",
    "tvzvezda.ru",
    "life.ru",
    "rbc.ru",
    "gazeta.ru",
    "iz.ru",
    "msk.ru",
    "argumenti.ru",
    "vk.com", "vkontakte.ru",
    "ok.ru", "odnoklassniki.ru",
    "mail.ru", "bk.ru", "inbox.ru", "list.ru",
  };
}

std::vector<std::string> DEEOSShield::GetBuiltinTrackers() {
  return {
    "mc.yandex.ru",
    "metrika.yandex.ru",
    "yandex-team.ru",
    "counter.yadro.ru",
  };
}

std::vector<std::string> DEEOSShield::GetBuiltinPhishingList() {
  return {};
}

}  // namespace deeos
