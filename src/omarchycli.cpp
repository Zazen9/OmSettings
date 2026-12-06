#include "omarchycli.h"

#include <QEventLoopLocker>
#include <QProcess>

#include <algorithm>

#include <memory>

OmarchyCli::OmarchyCli(QString program, QObject *parent) : QObject(parent), m_program(std::move(program)) {}

void OmarchyCli::run(const QStringList &arguments, Callback done) {
    auto *process = new QProcess(this);
    // Held until the job finishes: closing the last window must not cut off a
    // theme switch halfway.
    auto locker = std::make_shared<QEventLoopLocker>();

    connect(process, &QProcess::finished, this, [process, done, locker](int exitCode, QProcess::ExitStatus status) {
        Result result;
        result.exitCode = status == QProcess::NormalExit ? exitCode : -1;
        result.output = QString::fromUtf8(process->readAllStandardOutput()).trimmed();
        result.error = QString::fromUtf8(process->readAllStandardError()).trimmed();
        process->deleteLater();
        done(result);
    });
    connect(process, &QProcess::errorOccurred, this, [this, process, done, locker](QProcess::ProcessError error) {
        // A crash or timeout still ends in finished(); only a command that
        // never started needs answering here.
        if (error != QProcess::FailedToStart)
            return;
        Result result;
        result.error = tr("Couldn't run %1. Is Omarchy installed?").arg(m_program);
        process->deleteLater();
        done(result);
    });

    process->start(m_program, arguments);
}

QString OmarchyCli::display(const QStringList &arguments) {
    QStringList words{"omarchy"};
    for (const QString &argument : arguments) {
        const bool plain = !argument.isEmpty()
                           && std::all_of(argument.begin(), argument.end(), [](QChar c) {
                                  return c.isLetterOrNumber() || QStringLiteral("-_./=:%+").contains(c);
                              });
        words << (plain ? argument : "\"" + QString(argument).replace("\"", "\\\"") + "\"");
    }
    return words.join(' ');
}
