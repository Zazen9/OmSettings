#pragma once

#include <QObject>
#include <QStringList>

#include <functional>

// Runs `omarchy` commands without blocking the window. Every setting the app
// changes goes through Omarchy's own command line, so the app stays in step
// with Omarchy updates and with changes made from a terminal or the bar.
class OmarchyCli : public QObject {
    Q_OBJECT

public:
    struct Result {
        int exitCode = -1;
        QString output;
        QString error;
        bool ok() const { return exitCode == 0; }
    };
    using Callback = std::function<void(const Result &)>;

    // `program` is the omarchy command; tests hand in a fake one.
    explicit OmarchyCli(QString program = "omarchy", QObject *parent = nullptr);

    QString program() const { return m_program; }

    // Runs `omarchy <arguments>` and calls `done` with what it printed. A job
    // holds the event loop open until it finishes, so a change still lands
    // when the window is closed while it runs.
    void run(const QStringList &arguments, Callback done);

    // The command as a person would type it, for the "Show command" line.
    static QString display(const QStringList &arguments);

private:
    QString m_program;
};
