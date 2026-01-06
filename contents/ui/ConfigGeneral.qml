import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: root

    property alias cfg_serverUrl: serverUrl.text
    property alias cfg_username: username.text
    property alias cfg_password: password.text
    property alias cfg_apiVersion: apiVersion.text
    property alias cfg_clientName: clientName.text
    property alias cfg_randomBatchSize: batchSize.value

    Kirigami.FormLayout {
        QQC2.TextField {
            id: serverUrl
            Kirigami.FormData.label: "Server URL"
            placeholderText: "https://navidrome.example.com"
        }

        QQC2.TextField {
            id: username
            Kirigami.FormData.label: "Username"
        }

        QQC2.TextField {
            id: password
            Kirigami.FormData.label: "Password"
            echoMode: TextInput.Password
        }

        QQC2.TextField {
            id: apiVersion
            Kirigami.FormData.label: "Subsonic API Version"
        }

        QQC2.TextField {
            id: clientName
            Kirigami.FormData.label: "Client Name"
        }

        QQC2.SpinBox {
            id: batchSize
            Kirigami.FormData.label: "Random batch size"
            from: 1
            to: 200
            stepSize: 1
        }
    }
}
