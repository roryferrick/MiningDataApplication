import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * CobaltApp
 *
 * The user can pick any of the displayable tables from a dropdown and load it 
 * into the data area, Filter GeolMinOcc by Commodity + Ftr_Type using stored
 * procedure sp_filter_GMO_by_commodity_type, and/or Clean the .111 USGS 
 * indicator from Resources.Contained using stored procedure 
 * sp_clean_resources_indicator.
 *
 * Build:
 *     javac DBConfig.java CobaltApp.java
 * Run:
 *     java -cp ".;mysql-connector-j-9.7.0.jar" CobaltApp
 */
public class CobaltApp {


    private static final String[] DISPLAY_TABLES = {
        "Loc_Pt", "Loc_Poly", "GeolMinOcc", "Production", "Resources",
        "Loc_Pt_OtherName", "Loc_Pt_County", "Loc_Pt_Commodity",
        "GMO_ValueMat", "GMO_AssocMat", "GMO_MinStyle", "GMO_HostName",
        "GMO_HostLitho", "GMO_HostAge", "GMO_Alteration", "GMO_Commodity",
        "Production_RefID", "Feature", "Reference"
    };

    private JFrame             frame;
    private JComboBox<String>  tableDropdown;
    private JTextField         commodityField;
    private JTextField         ftrTypeField;
    private JTable             dataTable;
    private DefaultTableModel  tableModel;
    private JLabel             statusLabel;

    public static void main(String[] args) {
        if (args.length >= 1) System.setProperty("cobalt.user",     args[0]);
        if (args.length >= 2) System.setProperty("cobalt.password", args[1]);
        if (args.length >= 3) System.setProperty("cobalt.host",     args[2]);

        // Verify the JDBC driver is on the classpath
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            JOptionPane.showMessageDialog(null,
                "MySQL JDBC driver not found on classpath.\n\n" +
                "Download mysql-connector-j-9.7.0.jar from\n" +
                "https://dev.mysql.com/downloads/connector/j/\n" +
                "and run with:\n" +
                "  java -cp .:mysql-connector-j-9.7.0.jar CobaltApp",
                "Driver Missing", JOptionPane.ERROR_MESSAGE);
            return;
        }

        SwingUtilities.invokeLater(() -> new CobaltApp().buildGUI());
    }

    private static String url() {
        String host = System.getProperty("cobalt.host", DBConfig.HOST);
        return "jdbc:mysql://" + host + ":" + DBConfig.PORT + "/" + DBConfig.DATABASE
             + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    }
    private static String user() {
        return System.getProperty("cobalt.user", DBConfig.USER);
    }
    private static String pass() {
        return System.getProperty("cobalt.password", DBConfig.PASSWORD);
    }

    private static Connection connect() throws SQLException {
        return DriverManager.getConnection(url(), user(), pass());
    }

    
    // GUI construction
    private void buildGUI() {
        frame = new JFrame("Cobalt Prototype - USGS Mining Database");
        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        frame.setLayout(new BorderLayout(6, 6));

        // Top of screen user choices
        JPanel controls = new JPanel();
        controls.setLayout(new BoxLayout(controls, BoxLayout.Y_AXIS));
        controls.setBorder(BorderFactory.createEmptyBorder(8, 8, 8, 8));
        controls.add(buildTableSection());
        controls.add(Box.createVerticalStrut(6));
        controls.add(buildProc1Section());
        controls.add(Box.createVerticalStrut(6));
        controls.add(buildProc2Section());

        tableModel = new DefaultTableModel() {
            @Override public boolean isCellEditable(int r, int c) { return false; }
        };
        dataTable = new JTable(tableModel);
        dataTable.setAutoResizeMode(JTable.AUTO_RESIZE_OFF);
        dataTable.setFillsViewportHeight(true);
        dataTable.setRowHeight(22);
        dataTable.getTableHeader().setReorderingAllowed(false);
        JScrollPane scroll = new JScrollPane(dataTable);

        // Bottom of the screen label
        statusLabel = new JLabel(" Ready. Connecting to: " + url());
        statusLabel.setBorder(BorderFactory.createEmptyBorder(4, 8, 4, 8));

        frame.add(controls,    BorderLayout.NORTH);
        frame.add(scroll,      BorderLayout.CENTER);
        frame.add(statusLabel, BorderLayout.SOUTH);

        frame.setSize(1100, 650);
        frame.setLocationRelativeTo(null);
        frame.setVisible(true);

        testConnectionInBackground();
    }

    private JPanel buildTableSection() {
        JPanel p = new JPanel(new FlowLayout(FlowLayout.LEFT, 8, 4));
        p.setBorder(BorderFactory.createTitledBorder("View Table"));

        tableDropdown = new JComboBox<>(DISPLAY_TABLES);
        JButton load = new JButton("Load Table");
        load.addActionListener(this::onLoadTable);

        p.add(new JLabel("Table:"));
        p.add(tableDropdown);
        p.add(load);
        return p;
    }

    private JPanel buildProc1Section() {
        JPanel p = new JPanel(new FlowLayout(FlowLayout.LEFT, 8, 4));
        p.setBorder(BorderFactory.createTitledBorder(
            "Procedure 1: Filter GeolMinOcc by Commodity + Feature Type"));

        commodityField = new JTextField("cobalt", 10);
        ftrTypeField   = new JTextField("Deposit", 10);
        JButton run = new JButton("Run Filter");
        run.addActionListener(this::onRunProc1);

        p.add(new JLabel("Commodity:"));
        p.add(commodityField);
        p.add(new JLabel("Ftr_Type:"));
        p.add(ftrTypeField);
        p.add(run);
        return p;
    }

    private JPanel buildProc2Section() {
        JPanel p = new JPanel(new FlowLayout(FlowLayout.LEFT, 8, 4));
        p.setBorder(BorderFactory.createTitledBorder(
            "Procedure 2: Clean .111 Indicator from Resources"));

        JButton run = new JButton("Run Cleaner");
        run.addActionListener(this::onRunProc2);

        p.add(new JLabel("Strips the USGS .111 indicator from Contained values."));
        p.add(run);
        return p;
    }

    // Action handlers
    
    private void onLoadTable(ActionEvent ev) {
        String tbl = (String) tableDropdown.getSelectedItem();
        if (tbl == null) return;
        String sql = "SELECT * FROM `" + tbl + "`";
        runQueryAndDisplay(sql, "Loaded " + tbl);
    }

    private void onRunProc1(ActionEvent ev) {
        String commodity = commodityField.getText().trim();
        String ftrType   = ftrTypeField.getText().trim();
        if (commodity.isEmpty() || ftrType.isEmpty()) {
            JOptionPane.showMessageDialog(frame,
                "Both Commodity and Ftr_Type are required.",
                "Missing input", JOptionPane.WARNING_MESSAGE);
            return;
        }
        statusLabel.setText(" Running sp_filter_GMO_by_commodity_type('"
                          + commodity + "', '" + ftrType + "') ...");

        new SwingWorker<TableData, Void>() {
            @Override protected TableData doInBackground() throws SQLException {
                try (Connection c = connect();
                     CallableStatement cs = c.prepareCall(
                         "{call sp_filter_GMO_by_commodity_type(?, ?)}")) {
                    cs.setString(1, commodity);
                    cs.setString(2, ftrType);
                    try (ResultSet rs = cs.executeQuery()) {
                        return readResultSet(rs);
                    }
                }
            }
            @Override protected void done() {
                try {
                    TableData td = get();
                    populateTable(td);
                    statusLabel.setText(" Procedure 1: " + td.rows.size() + " rows.");
                } catch (Exception e) {
                    showError("Procedure 1 failed", e);
                }
            }
        }.execute();
    }

    private void onRunProc2(ActionEvent ev) {
        statusLabel.setText(" Running sp_clean_resources_indicator() ...");

        new SwingWorker<TableData, Void>() {
            @Override protected TableData doInBackground() throws SQLException {
                try (Connection c = connect();
                     CallableStatement cs = c.prepareCall(
                         "{call sp_clean_resources_indicator()}");
                     ResultSet rs = cs.executeQuery()) {
                    return readResultSet(rs);
                }
            }
            @Override protected void done() {
                try {
                    TableData td = get();
                    populateTable(td);
                    statusLabel.setText(" Procedure 2: " + td.rows.size() + " rows.");
                } catch (Exception e) {
                    showError("Procedure 2 failed", e);
                }
            }
        }.execute();
    }


    // Query Helpers 

    private void runQueryAndDisplay(String sql, String successMessage) {
        statusLabel.setText(" Loading...");
        new SwingWorker<TableData, Void>() {
            @Override protected TableData doInBackground() throws SQLException {
                try (Connection c = connect();
                     Statement st = c.createStatement();
                     ResultSet rs = st.executeQuery(sql)) {
                    return readResultSet(rs);
                }
            }
            @Override protected void done() {
                try {
                    TableData td = get();
                    populateTable(td);
                    statusLabel.setText(" " + successMessage + ": "
                                      + td.rows.size() + " rows, "
                                      + td.columns.length + " cols.");
                } catch (Exception e) {
                    showError("Query failed", e);
                }
            }
        }.execute();
    }

    private void testConnectionInBackground() {
        new SwingWorker<String, Void>() {
            @Override protected String doInBackground() {
                try (Connection c = connect()) {
                    return "Connected: " + url();
                } catch (SQLException e) {
                    return "Connection FAILED: " + e.getMessage();
                }
            }
            @Override protected void done() {
                try { statusLabel.setText(" " + get()); }
                catch (Exception ignored) {}
            }
        }.execute();
    }

    private static TableData readResultSet(ResultSet rs) throws SQLException {
        ResultSetMetaData md = rs.getMetaData();
        int n = md.getColumnCount();
        String[] cols = new String[n];
        for (int i = 0; i < n; i++) cols[i] = md.getColumnLabel(i + 1);

        List<Object[]> rows = new ArrayList<>();
        while (rs.next()) {
            Object[] row = new Object[n];
            for (int i = 0; i < n; i++) {
                Object v = rs.getObject(i + 1);
                row[i] = (v == null) ? "" : v.toString();
            }
            rows.add(row);
        }
        TableData td = new TableData();
        td.columns = cols;
        td.rows    = rows;
        return td;
    }

    private void populateTable(TableData td) {
        tableModel.setDataVector(td.rows.toArray(new Object[0][]), td.columns);
        for (int c = 0; c < dataTable.getColumnCount(); c++) {
            dataTable.getColumnModel().getColumn(c).setPreferredWidth(140);
        }
    }

    private void showError(String title, Exception e) {
        JOptionPane.showMessageDialog(frame,
            e.getMessage(), title, JOptionPane.ERROR_MESSAGE);
        statusLabel.setText(" " + title + ": " + e.getMessage());
    }

    private static class TableData {
        String[]       columns;
        List<Object[]> rows;
    }
}
