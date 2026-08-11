// =============================================================================
// Dereross Browser — deeos_browser_main.cc
// Точка входу браузера Dereross (DEEOS).
// =============================================================================

#include "deeos/browser/deeos_browser_main.h"
#include "deeos/browser/deeos_content_client.h"
#include "deeos/ai_engine/ai_sidebar.h"
#include "deeos/shield/deeos_shield.h"

#include "content/public/app/content_main.h"
#include "content/public/browser/browser_main_runner.h"

namespace deeos {

constexpr char kDEEOSVersion[] = "0.1.0-alpha";
constexpr char kDEEOSName[]    = "Dereross";

DEEOSBrowserMain::DEEOSBrowserMain() {}
DEEOSBrowserMain::~DEEOSBrowserMain() = default;

void DEEOSBrowserMain::PreMainMessageLoopRun() {
  InitializeDEEOSShield();
  InitializeAIEngine();
}

void DEEOSBrowserMain::InitializeDEEOSShield() {
  // DEEOS Shield: захист від RU-контенту, трекерів, фішингу
  shield_ = std::make_unique<DEEOSShield>();
  shield_->LoadBlocklists();
  shield_->Enable();
}

void DEEOSBrowserMain::InitializeAIEngine() {
  // AI Engine: нативний помічник (не розширення!)
  ai_engine_ = std::make_unique<AIEngine>();
  ai_engine_->Initialize();
}

}  // namespace deeos

// Головна функція — замінює ChromeMain
int DEEOSMain(int argc, const char** argv) {
  deeos::DEEOSBrowserMain deeos_main;

  deeos::DEEOSContentClient content_client;
  content::SetContentClient(&content_client);

  content::ContentMainParams params(&content_client);
  params.argc = argc;
  params.argv = argv;

  return content::ContentMain(std::move(params));
}
