#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QStringList>
#include <QTimer>

#include "omarchycli.h"

// The settings the window shows, read from and written through `omarchy`
// commands. It follows Omarchy's state files, so a change made in a terminal
// or from the bar shows up here at once.
class Backend : public QObject {
    Q_OBJECT
    Q_PROPERTY(QStringList themes READ themes NOTIFY themesChanged)
    Q_PROPERTY(QString currentTheme READ currentTheme NOTIFY currentThemeChanged)
    Q_PROPERTY(QString layout READ layout NOTIFY layoutChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(QString error READ error NOTIFY errorChanged)
    Q_PROPERTY(QString lastCommand READ lastCommand NOTIFY lastCommandChanged)

public:
    explicit Backend(QObject *parent = nullptr);
    // `program` is the omarchy command and `stateDir` Omarchy's state folder
    // (~/.local/state/omarchy); tests hand in fakes of both.
    Backend(const QString &program, const QString &stateDir, QObject *parent = nullptr);

    QStringList themes() const { return m_themes; }
    QString currentTheme() const { return m_currentTheme; }
    QString layout() const { return m_layout; }
    bool busy() const { return m_jobs > 0; }
    QString error() const { return m_error; }
    QString lastCommand() const { return m_lastCommand; }

    // Reads every setting again.
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void setTheme(const QString &name);
    // dwindle, scrolling or floating: the layout of workspaces without one of
    // their own.
    Q_INVOKABLE void setLayout(const QString &layout);
    Q_INVOKABLE void clearError();

signals:
    void themesChanged();
    void currentThemeChanged();
    void layoutChanged();
    void busyChanged();
    void errorChanged();
    void lastCommandChanged();

private:
    // Runs a command, counting it as busy and reporting a failure.
    void run(const QStringList &arguments, OmarchyCli::Callback done);
    // Runs a command that changes a setting, and shows it as the last command.
    void change(const QStringList &arguments);
    void setError(const QString &error);
    void watch();

    OmarchyCli m_cli;
    QString m_stateDir;
    QFileSystemWatcher m_watcher;
    // A theme switch rewrites many files at once; read the state once they settle.
    QTimer m_settle;

    QStringList m_themes;
    QString m_currentTheme;
    QString m_layout;
    int m_jobs = 0;
    QString m_error;
    QString m_lastCommand;
};
