import QtTest
import org.kde.plasma.private.kicker as K

TestCase {
    name: "FavoritesRows"
    property var fav: K.KAStatsFavoritesModel {}

    function test_rows() {
        fav.initForClient("org.kde.plasma.favorites.applications")
        var n = -1
        try { n = fav.rowCount() } catch (e) { console.log("ROWCOUNT_ERR=" + e) }
        console.log("ROWCOUNT=" + n)
        console.log("IS_FAV_KONSOLE=" + fav.isFavorite("applications:org.kde.konsole.desktop"))
        verify(true)
    }
}
