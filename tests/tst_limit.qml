import QtTest
import org.kde.plasma.private.kicker as K

TestCase {
    name: "FavoritesLimit"

    property var fav: K.KAStatsFavoritesModel {}

    function test_build_query() {
        console.log("MODEL_CREATED=" + (fav !== null))
        fav.initForClient("org.example.testapplet")
        console.log("INIT_FOR_CLIENT_DONE rows=" + fav.rowCount)
        verify(true)
    }
}