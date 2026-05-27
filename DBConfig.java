/**
 * DBConfig — MySQL connection settings.
 */
public final class DBConfig {
    public static final String HOST     = "localhost";
    public static final int    PORT     = 3306;
    public static final String DATABASE = "cobalt";
    public static final String USER     = "root";
    public static final String PASSWORD = "pass";
    public static String url() {
        return "jdbc:mysql://" + HOST + ":" + PORT + "/" + DATABASE
             + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    }

    private DBConfig() {}
}
