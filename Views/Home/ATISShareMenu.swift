import SwiftUI

struct ATISShareMenu: View {
    let export: ATISExport

    var body: some View {
        ShareLink(
            "ui.share.action",
            item: export.plainText,
            subject: Text(export.title)
        )
#if os(iOS)
        Button("ui.share.copy", systemImage: "doc.on.doc") {
            UIPasteboard.general.string = export.plainText
        }
#endif



        Menu("ui.share.file", systemImage: "doc.badge.arrow.up") {
            ShareLink(
                "ui.share.format.txt",
                item: ATISTextFile(export: export),
                preview: SharePreview(String(format: String(localized: "ui.share.file.txtPreview"), export.title), icon: Image(systemName: "doc.plaintext"))
            )
            ShareLink(
                "ui.share.format.csv",
                item: ATISCSVFile(export: export),
                preview: SharePreview(String(format: String(localized: "ui.share.file.csvPreview"), export.title), icon: Image(systemName: "tablecells"))
            )
#if os(iOS)
            ShareLink(
                "ui.share.format.pdf",
                item: ATISPDFFile(export: export),
                preview: SharePreview(String(format: String(localized: "ui.share.file.pdfPreview"), export.title), icon: Image(systemName: "doc.richtext"))
            )
#endif
        }

#if os(iOS)
        Button("ui.share.print", systemImage: "printer") {
            printATIS()
        }
#endif
    }

#if os(iOS)
    private func printATIS() {
        let printController = UIPrintInteractionController.shared
        let printInfo = UIPrintInfo(dictionary: nil)
        printInfo.jobName = export.title
        printInfo.outputType = .general
        printController.printInfo = printInfo
        printController.printingItem = export.pdfData

        if let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap(\.windows)
            .first(where: \.isKeyWindow) {
            printController.present(from: window.bounds, in: window, animated: true)
        } else {
            printController.present(animated: true)
        }
    }
#endif
}
