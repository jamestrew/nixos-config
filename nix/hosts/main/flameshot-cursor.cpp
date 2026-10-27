#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>
#include <QScreen>
#include <QTextStream>
#include <cstdio>
#include <unistd.h>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    const auto args = app.arguments();
    const bool printScreen = args.size() == 2 && args[1] == "--print-screen";
    if (args.size() != 1 && !printScreen) {
        QTextStream(stderr) << "Usage: flameshot-cursor [--print-screen]\n";
        return 2;
    }

    // Wayland hides the global cursor from Qt; ask the compositor, not QCursor.
    QProcess hyprctl;
    hyprctl.start("hyprctl", {"-j", "cursorpos"});
    if (!hyprctl.waitForFinished(2000) || hyprctl.exitStatus() != QProcess::NormalExit
        || hyprctl.exitCode() != 0) {
        QTextStream(stderr) << "flameshot-cursor: cannot read Hyprland cursor position\n";
        return 1;
    }
    const auto cursor = QJsonDocument::fromJson(hyprctl.readAllStandardOutput()).object();
    if (!cursor["x"].isDouble() || !cursor["y"].isDouble()) {
        QTextStream(stderr) << "flameshot-cursor: invalid Hyprland cursor position\n";
        return 1;
    }

    // Use Qt's logical geometries and ordering, just like Flameshot. This also
    // handles scaled/rotated outputs without relying on Hyprland monitor IDs.
    const QPoint position(cursor["x"].toInt(), cursor["y"].toInt());
    const auto screens = app.screens();
    for (int index = 0; index < screens.size(); ++index) {
        if (!screens[index]->geometry().contains(position))
            continue;
        if (printScreen) {
            QTextStream(stdout) << index << '\t' << screens[index]->name() << '\n';
            return 0;
        }
        const auto number = QByteArray::number(index);
        execlp("flameshot", "flameshot", "screen", "--number", number.constData(),
               "--edit", "--clipboard", static_cast<char *>(nullptr));
        std::perror("flameshot-cursor: flameshot");
        return 1;
    }
    QTextStream(stderr) << "flameshot-cursor: no Qt screen contains the cursor\n";
    return 1;
}
