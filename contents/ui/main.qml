import QtQuick
import QtQuick.Layouts
import QtMultimedia
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    readonly property string serverUrl: (Plasmoid.configuration.serverUrl || "").trim()
    readonly property string username: (Plasmoid.configuration.username || "").trim()
    readonly property string password: Plasmoid.configuration.password || ""
    readonly property string apiVersion: (Plasmoid.configuration.apiVersion || "1.16.1").trim()
    readonly property string clientName: (Plasmoid.configuration.clientName || "navidrome-plasmoid").trim()
    readonly property int randomBatchSize: Plasmoid.configuration.randomBatchSize || 25

    readonly property bool configValid: serverUrl.length > 0 && username.length > 0 && password.length > 0
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool verticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property int panelCompactWidth: PlasmaCore.Units.gridUnit * 12
    readonly property int panelCompactHeight: PlasmaCore.Units.gridUnit * 2
    readonly property int desktopDefaultWidth: PlasmaCore.Units.gridUnit * 6
    readonly property int desktopDefaultHeight: PlasmaCore.Units.gridUnit * 12

    width: inPanel ? panelCompactWidth : desktopDefaultWidth
    height: inPanel ? panelCompactHeight : desktopDefaultHeight
    implicitWidth: width
    implicitHeight: height

    Layout.minimumWidth: inPanel ? (verticalPanel ? panelCompactHeight : panelCompactWidth) : -1
    Layout.preferredWidth: inPanel ? Layout.minimumWidth : -1
    Layout.minimumHeight: inPanel ? (verticalPanel ? panelCompactWidth : panelCompactHeight) : -1
    Layout.preferredHeight: inPanel ? Layout.minimumHeight : -1

    switchWidth: inPanel ? (verticalPanel ? panelCompactHeight : panelCompactWidth) : desktopDefaultWidth
    switchHeight: inPanel ? (verticalPanel ? panelCompactWidth : panelCompactHeight) : desktopDefaultHeight

    property var currentSong: null
    property bool currentSongStarred: false
    property var queue: []
    property var history: []
    property bool loading: false
    property string statusText: ""
    property string transientStatusText: ""

    readonly property bool isPlaying: player.playbackState === MediaPlayer.PlayingState
    readonly property string titleText: currentSong && currentSong.title ? currentSong.title : "Nothing playing"
    readonly property string artistText: currentSong && currentSong.artist ? currentSong.artist : ""
    readonly property string compactText: artistText.length > 0 ? (titleText + " - " + artistText) : titleText

    toolTipMainText: titleText
    toolTipSubText: artistText

    MediaPlayer {
        id: player
        audioOutput: AudioOutput {
            id: audioOutput
        }

        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.EndOfMedia) {
                playNext()
            }
        }

        onErrorChanged: {
            if (error !== MediaPlayer.NoError) {
                statusText = errorString
                playNext()
            }
        }
    }

    compactRepresentation: CompactRepresentation {
        controller: root
    }

    fullRepresentation: FullRepresentation {
        controller: root
    }

    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation

    onConfigValidChanged: {
        if (configValid) {
            statusText = ""
            transientStatusText = ""
            queue = []
            history = []
            currentSong = null
            currentSongStarred = false
            startPlaybackIfIdle()
        } else {
            stopPlayback()
            statusText = "Configure the widget to start playback"
            transientStatusText = ""
        }
    }

    Component.onCompleted: {
        if (configValid) {
            startPlaybackIfIdle()
        } else {
            statusText = "Configure the widget to start playback"
        }
    }

    function stopPlayback() {
        player.stop()
        currentSong = null
        currentSongStarred = false
        queue = []
        history = []
        transientStatusText = ""
    }

    function startPlaybackIfIdle() {
        if (!configValid) {
            return
        }
        if (!currentSong) {
            playNext()
        }
    }

    function playNext() {
        if (!configValid) {
            return
        }
        if (queue.length === 0) {
            if (loading) {
                return
            }
            loading = true
            fetchRandomSongs(Math.max(1, randomBatchSize), function(songs) {
                loading = false
                queue = songs
                if (queue.length > 0) {
                    playNext()
                } else {
                    statusText = "No songs returned from server"
                }
            }, function(errorMessage) {
                loading = false
                statusText = errorMessage
            })
            return
        }

        var nextSong = queue.shift()
        playSong(nextSong, false)
    }

    function playPrev() {
        if (!configValid) {
            return
        }
        if (history.length === 0) {
            return
        }
        var prevSong = history.pop()
        if (currentSong) {
            queue.unshift(currentSong)
        }
        playSong(prevSong, true)
    }

    function playSong(song, fromHistory) {
        if (!song) {
            return
        }
        if (currentSong && !fromHistory) {
            history.push(currentSong)
        }
        currentSong = song
        currentSongStarred = !!song.starred
        statusText = ""
        player.source = streamUrl(song.id)
        player.play()
    }

    function togglePlayPause() {
        if (!configValid) {
            return
        }
        if (player.playbackState === MediaPlayer.PlayingState) {
            player.pause()
            return
        }
        if (!currentSong) {
            playNext()
            return
        }
        player.play()
    }

    function toggleLike() {
        if (!configValid || !currentSong) {
            return
        }
        var target = currentSongStarred ? "unstar" : "star"
        apiRequest(target, { id: currentSong.id }, function() {
            currentSongStarred = !currentSongStarred
            currentSong.starred = currentSongStarred
            transientStatusText = currentSongStarred ? "Liked" : "Unliked"
        }, function(errorMessage) {
            transientStatusText = ""
            statusText = errorMessage
        })
    }

    function coverArtId(song) {
        if (!song) {
            return ""
        }
        if (song.coverArt !== undefined && song.coverArt !== null && song.coverArt !== "") {
            return song.coverArt
        }
        if (song.albumId !== undefined && song.albumId !== null && song.albumId !== "") {
            return song.albumId
        }
        if (song.id !== undefined && song.id !== null && song.id !== "") {
            return song.id
        }
        return ""
    }

    function coverUrl(coverId) {
        if (!configValid || coverId === undefined || coverId === null || coverId === "") {
            return ""
        }
        var params = authParams(false)
        params.id = coverId
        return endpointUrl("getCoverArt") + "?" + buildQuery(params)
    }

    function streamUrl(songId) {
        var params = authParams(false)
        params.id = songId
        return endpointUrl("stream") + "?" + buildQuery(params)
    }

    function fetchRandomSongs(count, onSuccess, onError) {
        apiRequest("getRandomSongs", { size: count }, function(response) {
            var block = response.randomSongs
            var songs = block ? normalizeSongList(block.song) : []
            onSuccess(songs)
        }, onError)
    }

    function normalizeSongList(list) {
        if (!list) {
            return []
        }
        if (Array.isArray(list)) {
            return list
        }
        return [list]
    }

    function apiRequest(endpoint, params, onSuccess, onError) {
        if (!configValid) {
            if (onError) {
                onError("Missing configuration")
            }
            return
        }
        var allParams = authParams(true)
        if (params) {
            for (var key in params) {
                allParams[key] = params[key]
            }
        }
        var xhr = new XMLHttpRequest()
        xhr.open("GET", endpointUrl(endpoint) + "?" + buildQuery(allParams))
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) {
                return
            }
            if (xhr.status !== 200) {
                if (onError) {
                    onError("HTTP " + xhr.status + " from server")
                }
                return
            }
            var payload = null
            try {
                payload = JSON.parse(xhr.responseText)
            } catch (err) {
                if (onError) {
                    onError("Invalid JSON response")
                }
                return
            }
            var response = payload["subsonic-response"]
            if (!response || response.status !== "ok") {
                if (onError) {
                    var message = "Server returned an error"
                    if (response && response.error && response.error.message) {
                        message = response.error.message
                    }
                    onError(message)
                }
                return
            }
            if (onSuccess) {
                onSuccess(response)
            }
        }
        xhr.send()
    }

    function authParams(includeFormat) {
        var salt = Math.floor(Math.random() * 1000000000).toString()
        var token = Qt.md5(password + salt)
        var params = {
            u: username,
            t: token,
            s: salt,
            v: apiVersion,
            c: clientName
        }
        if (includeFormat) {
            params.f = "json"
        }
        return params
    }

    function restBase() {
        var url = serverUrl
        if (url.length === 0) {
            return ""
        }
        if (url.charAt(url.length - 1) === "/") {
            url = url.slice(0, url.length - 1)
        }
        if (endsWith(url, "/rest")) {
            return url + "/"
        }
        return url + "/rest/"
    }

    function endpointUrl(endpoint) {
        if (endpoint.indexOf(".view") !== -1) {
            return restBase() + endpoint
        }
        return restBase() + endpoint + ".view"
    }

    function buildQuery(params) {
        var parts = []
        for (var key in params) {
            if (params[key] === undefined || params[key] === null) {
                continue
            }
            parts.push(encodeURIComponent(key) + "=" + encodeURIComponent(params[key]))
        }
        return parts.join("&")
    }

    function endsWith(text, suffix) {
        return text.indexOf(suffix, text.length - suffix.length) !== -1
    }
}
