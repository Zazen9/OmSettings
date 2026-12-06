#include "backend.h"

#include <QFileInfo>
#include <QStandardPaths>

namespace {

QString defaultStateDir() {
    return QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation) + "/omarchy";
}

const QStringList layouts{"dwindle", "scrolling", "floating"};

} // namespace

Backend::Backend(QObject *parent) : Backend("omarchy", defaultStateDir(), parent) {}

Backend::Backend(const QString &program, const QString &stateDir, QObject *parent)
    : QObject(parent), m_cli(program), m_stateDir(stateDir) {
    m_settle.setSingleShot(true);
    m_settle.setInterval(200);
    connect(&m_settle, &QTimer::timeout, this, &Backend::refresh);
    // Omarchy replaces its state files rather than writing into them, which
    // drops a watched file, so it watches the folders and re-arms.
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] {
        watch();
        m_settle.start();
    });
    watch();
    refresh();
}

void Backend::watch() {
    // The theme's name lives in current/, the default layout in
    // workspace-layouts/; the state folder itself catches either appearing.
    for (const QString &path : {m_stateDir, m_stateDir + "/current", m_stateDir + "/workspace-layouts"})
        if (QFileInfo(path).isDir() && !m_watcher.directories().contains(path))
            m_watcher.addPath(path);
}

void Backend::refresh() {
    run({"theme", "list"}, [this](const OmarchyCli::Result &result) {
        const QStringList themes = result.output.split('\n', Qt::SkipEmptyParts);
        if (themes != m_themes) {
            m_themes = themes;
            emit themesChanged();
        }
    });
    run({"theme", "current"}, [this](const OmarchyCli::Result &result) {
        if (result.output != m_currentTheme) {
            m_currentTheme = result.output;
            emit currentThemeChanged();
        }
    });
    run({"hyprland", "workspace", "layout", "default"}, [this](const OmarchyCli::Result &result) {
        const QString layout = layouts.contains(result.output) ? result.output : QString();
        if (layout != m_layout) {
            m_layout = layout;
            emit layoutChanged();
        }
    });
}

void Backend::setTheme(const QString &name) {
    if (name.isEmpty() || name == m_currentTheme)
        return;
    change({"theme", "set", name});
}

void Backend::setLayout(const QString &layout) {
    if (!layouts.contains(layout) || layout == m_layout)
        return;
    change({"hyprland", "workspace", "layout", "default", layout});
}

void Backend::clearError() {
    setError(QString());
}

void Backend::change(const QStringList &arguments) {
    m_lastCommand = OmarchyCli::display(arguments);
    emit lastCommandChanged();
    setError(QString());
    // The state watcher usually sees the change first; reading again here
    // covers a command that changes nothing it watches.
    run(arguments, [this](const OmarchyCli::Result &) { refresh(); });
}

void Backend::run(const QStringList &arguments, OmarchyCli::Callback done) {
    if (m_jobs++ == 0)
        emit busyChanged();
    m_cli.run(arguments, [this, arguments, done](const OmarchyCli::Result &result) {
        if (result.ok()) {
            done(result);
        } else {
            // Omarchy's own message says what went wrong; its last line is the point.
            const QString message = result.error.isEmpty() ? result.output : result.error;
            setError(message.isEmpty() ? tr("%1 failed").arg(OmarchyCli::display(arguments))
                                       : message.section('\n', -1));
        }
        if (--m_jobs == 0)
            emit busyChanged();
    });
}

void Backend::setError(const QString &error) {
    if (error == m_error)
        return;
    m_error = error;
    emit errorChanged();
}
