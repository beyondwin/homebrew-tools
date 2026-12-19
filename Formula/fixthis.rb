# FixThis CLI/MCP 설치 레시피.
# 제품 소스와 사용법은 https://github.com/beyondwin/FixThis
# bottle 블록은 brew pr-pull 워크플로가 갱신합니다. 손으로 고치지 않습니다.
class Fixthis < Formula
  desc "Agent-first feedback handoff for Jetpack Compose Android apps"
  homepage "https://github.com/beyondwin/FixThis"
  url "https://github.com/beyondwin/FixThis/releases/download/v1.7.0/fixthis-cli-mcp-v1.7.0.tar.gz"
  sha256 "a49915762373d2a4641c174bf1f924db2fcb82f75d93e2fcc1f879180d6d9478"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/beyondwin/homebrew-tools/releases/download/fixthis-1.7.0"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "f600b525867bb4ac338939ec295e48512f193ec5b2a6a6a294b347b5a2584c4f"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "8b12770ebf8937f6734e29b4bf37297a0ed58d5ad6c17206fecf4183f6703d12"
  end

  depends_on "openjdk@21"

  def install
    # CLI가 MCP 서버를 옆 폴더에서 찾으므로 묶음을 그대로 둡니다.
    libexec.install Dir["*"]

    # 시스템에 있는 다른 JDK를 쓰지 않도록 Homebrew JDK 21을 고정합니다.
    java_home = formula_opt_prefix("openjdk@21")
    (bin/"fixthis").write_env_script libexec/"fixthis/bin/fixthis", JAVA_HOME: java_home
    (bin/"fixthis-mcp").write_env_script libexec/"fixthis-mcp/bin/fixthis-mcp", JAVA_HOME: java_home
  end

  def caveats
    <<~EOS
      From a Jetpack Compose Android app:

        fixthis install-agent --project-dir . --target all --verify --json

      Docs: https://github.com/beyondwin/FixThis
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fixthis --version")
    assert_match "Usage", shell_output("#{bin}/fixthis --help")
    assert_predicate bin/"fixthis-mcp", :executable?
  end
end
