import UIKit
import WebKit

/// 未末音乐 iOS 壳：用 WKWebView 承载线上 PWA，保留全屏、后台音频、下拉刷新和错误重试。
final class WebViewController: UIViewController {
    private let startURL = URL(string: "https://weimomusic.onrender.com/")!
    private let allowedHostSuffix = "onrender.com"

    private var webView: WKWebView!
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let spinner = UIActivityIndicatorView(style: .large)
    private let errorContainer = UIView()
    private let errorLabel = UILabel()
    private var progressObservation: NSKeyValueObservation?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.992, green: 0.969, blue: 0.965, alpha: 1)
        configureWebView()
        configureOverlay()
        loadStartPage()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }

    deinit {
        progressObservation?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }

    private func configureWebView() {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        if #available(iOS 15.4, *) {
            configuration.preferences.isElementFullscreenEnabled = true
        }

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        // 让页面自己用 env(safe-area-inset-*) 处理刘海/灵动岛，避免双重留白
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true

        let refresh = UIRefreshControl()
        refresh.tintColor = UIColor(red: 0.886, green: 0.333, blue: 0.310, alpha: 1)
        refresh.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        webView.scrollView.refreshControl = refresh

        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        self.webView = webView

        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            guard let self else { return }
            let value = Float(webView.estimatedProgress)
            self.progressView.setProgress(value, animated: true)
            self.progressView.isHidden = value >= 0.999
        }
    }

    private func configureOverlay() {
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.progressTintColor = UIColor(red: 0.886, green: 0.333, blue: 0.310, alpha: 1)
        progressView.trackTintColor = .clear
        progressView.isHidden = true
        view.addSubview(progressView)

        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.color = UIColor(red: 0.886, green: 0.333, blue: 0.310, alpha: 1)
        spinner.hidesWhenStopped = true
        view.addSubview(spinner)

        errorContainer.translatesAutoresizingMaskIntoConstraints = false
        errorContainer.backgroundColor = view.backgroundColor
        errorContainer.isHidden = true
        view.addSubview(errorContainer)

        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.numberOfLines = 0
        errorLabel.textAlignment = .center
        errorLabel.font = .preferredFont(forTextStyle: .body)
        errorLabel.textColor = .secondaryLabel

        let retry = UIButton(type: .system)
        retry.translatesAutoresizingMaskIntoConstraints = false
        retry.setTitle("重新加载", for: .normal)
        retry.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        retry.setTitleColor(.white, for: .normal)
        retry.backgroundColor = UIColor(red: 0.886, green: 0.333, blue: 0.310, alpha: 1)
        retry.layer.cornerRadius = 12
        retry.contentEdgeInsets = UIEdgeInsets(top: 12, left: 26, bottom: 12, right: 26)
        retry.addTarget(self, action: #selector(retryLoad), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [errorLabel, retry])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 18
        stack.alignment = .center
        errorContainer.addSubview(stack)

        NSLayoutConstraint.activate([
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            progressView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            progressView.heightAnchor.constraint(equalToConstant: 2),

            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            errorContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorContainer.topAnchor.constraint(equalTo: view.topAnchor),
            errorContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: errorContainer.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: errorContainer.trailingAnchor, constant: -32),
            stack.centerYAnchor.constraint(equalTo: errorContainer.centerYAnchor),
        ])
    }

    private func loadStartPage() {
        var request = URLRequest(url: startURL)
        request.cachePolicy = .useProtocolCachePolicy
        webView.load(request)
        spinner.startAnimating()
    }

    @objc private func retryLoad() {
        errorContainer.isHidden = true
        loadStartPage()
    }

    @objc private func pullToRefresh() {
        webView.reload()
    }

    @objc private func handleForeground() {
        // 进程被系统回收后 WebView 会变成空白，这里补一次加载
        if webView.url == nil && !webView.isLoading {
            loadStartPage()
        }
    }

    private func showError(_ message: String) {
        spinner.stopAnimating()
        progressView.isHidden = true
        errorLabel.text = message
        errorContainer.isHidden = false
        webView.scrollView.refreshControl?.endRefreshing()
    }

    private func isInternal(_ url: URL) -> Bool {
        guard let host = url.host else { return false }
        return host == "localhost" || host == "127.0.0.1" || host.hasSuffix(allowedHostSuffix)
    }
}

extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        errorContainer.isHidden = true
        progressView.isHidden = false
        spinner.startAnimating()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        spinner.stopAnimating()
        progressView.isHidden = true
        webView.scrollView.refreshControl?.endRefreshing()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        if (error as NSError).code == NSURLErrorCancelled { return }
        showError("网络连接失败\n\(error.localizedDescription)")
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if (error as NSError).code == NSURLErrorCancelled { return }
        showError("网络连接失败\n\(error.localizedDescription)")
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        // WebKit 渲染进程被系统回收时，直接重新加载，避免留下白屏
        webView.reload()
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        if let scheme = url.scheme?.lowercased(), ["http", "https"].contains(scheme) {
            if isInternal(url) {
                decisionHandler(.allow)
                return
            }
            if navigationAction.navigationType == .linkActivated {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
            return
        }

        if ["mailto", "tel", "sms"].contains(url.scheme?.lowercased() ?? "") {
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }
}

extension WebViewController: WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if let url = navigationAction.request.url {
            if isInternal(url) {
                webView.load(navigationAction.request)
            } else {
                UIApplication.shared.open(url)
            }
        }
        return nil
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping () -> Void
    ) {
        let alert = UIAlertController(title: "未末音乐", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道了", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        let alert = UIAlertController(title: "未末音乐", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in completionHandler(true) })
        present(alert, animated: true)
    }
}
