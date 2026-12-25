# FixThis CLI/MCP 설치 레시피.
# 제품 소스와 사용법은 https://github.com/beyondwin/FixThis
# bottle 블록은 brew pr-pull 워크플로가 갱신합니다. 손으로 고치지 않습니다.
class Fixthis < Formula
  desc "Agent-first feedback handoff for Jetpack Compose Android apps"
  homepage "https://github.com/beyondwin/FixThis"
  url "https://github.com/beyondwin/FixThis/releases/download/v1.7.3/fixthis-cli-mcp-v1.7.3.tar.gz"
  sha256 "6f24d66e108ee88f4332024ed66c6bf033177c068cc985fe2f463d94892e39ee"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/beyondwin/homebrew-tools/releases/download/fixthis-1.7.3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "77902f9e69c63f9b541fbb0605269679eba321f8429640bcf1e53536a50a16da"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ab9fd3c18bfad6c78c34af5e9b9a78380488a9ee9140f79fb3269d3a149b5bbe"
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
