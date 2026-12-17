#include "mainwindow.h"

#include <QApplication>
#include <QDialog>
#include <QDir>
#include <QLabel>
#include <QPushButton>
#include <QTextEdit>
#include <QTextStream>
#include <QTimer>

int main(int argc, char **argv)
{
    QApplication app(argc, argv);
    QTextStream out(stdout);
    const QString evidence = argc > 1 ? QString::fromLocal8Bit(argv[1]) : QString();
    MainWindow window;
    window.show();
    app.processEvents();

    QPushButton *check = nullptr;
    QPushButton *about = nullptr;
    for (auto *button : window.findChildren<QPushButton *>()) {
        if (button->text() == QStringLiteral("Проверить окружение")) check = button;
        if (button->text() == QStringLiteral("О программе")) about = button;
    }
    const auto *report = window.findChild<QTextEdit *>();
    if (!check || !about || !report) return 1;
    check->click();
    check->click(); // Re-running must recreate and remove the temporary connection safely.
    const auto body = report->toPlainText();
    out << body << '\n';
    if (!body.contains(QStringLiteral("QSQLITE"))
        || !body.contains(QStringLiteral("строк в пробной таблице: 2"))
        || !body.contains(QStringLiteral("Защищённое соединение поддерживается: да"))
        || !body.contains(QStringLiteral("https"))
        || !body.contains(QStringLiteral("Значок из ресурсов: загружен"))
        || !body.contains(QStringLiteral("Текст из ресурсов прочитан, байт: "))
        || body.contains(QStringLiteral("ОТКАЗ"))) return 2;
    if (!evidence.isEmpty() && !window.grab().save(QDir(evidence).filePath("01-diagnostics.png"))) return 3;

    bool aboutOk = false;
    QTimer::singleShot(0, [&] {
        auto *dialog = qobject_cast<QDialog *>(QApplication::activeModalWidget());
        if (!dialog) return;
        const auto *label = dialog->findChild<QLabel *>(QStringLiteral("textLabel"));
        aboutOk = label && label->text().contains(QStringLiteral("DeployDemo"));
        if (!evidence.isEmpty()) {
            aboutOk = aboutOk && dialog->grab().save(QDir(evidence).filePath("02-about.png"));
        }
        dialog->accept();
    });
    QTimer::singleShot(3000, &app, &QCoreApplication::quit);
    about->click();
    if (!aboutOk) return 4;
    out << "PASS: SQLite, TLS, SVG, resource text and UIC dialog.\n";
    return 0;
}
