/* Course: CSC409 Advanced Java Programming
 * Unit 2 and 4 lab: a Swing form backed by JDBC - insert, search, update, delete and
 * list student records in a JTable (the typical "GUI + database" lab program).
 * Run: java -cp h2-2.2.224.jar aj_jdbc_swing_student_form.java   (opens a window)
 * (MySQL: change URL/USER/PASSWORD and use mysql-connector-j-8.4.0.jar instead)
 */
import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.sql.*;

class aj_jdbc_swing_student_form extends JFrame {
    static final String URL = "jdbc:h2:mem:studentdb;DB_CLOSE_DELAY=-1";
    // MySQL: "jdbc:mysql://localhost:3306/studentdb"
    static final String USER = "sa";
    static final String PASSWORD = "";

    private final JTextField roll = new JTextField(6);
    private final JTextField name = new JTextField(15);
    private final JTextField program = new JTextField(10);
    private final DefaultTableModel model = new DefaultTableModel(new String[] {"Roll", "Name", "Program"}, 0);
    private final JLabel status = new JLabel(" ");
    private final Connection con;

    aj_jdbc_swing_student_form() throws SQLException {
        super("Student Records (Swing + JDBC)");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        con = DriverManager.getConnection(URL, USER, PASSWORD);
        try (Statement st = con.createStatement()) {
            st.executeUpdate("CREATE TABLE IF NOT EXISTS student (roll INT PRIMARY KEY, name VARCHAR(40), program VARCHAR(20))");
        }

        JPanel form = new JPanel();
        form.add(new JLabel("Roll"));
        form.add(roll);
        form.add(new JLabel("Name"));
        form.add(name);
        form.add(new JLabel("Program"));
        form.add(program);

        JPanel buttons = new JPanel();
        String[] actions = {"Insert", "Search", "Update", "Delete", "Clear"};
        for (String a : actions) {
            JButton b = new JButton(a);
            b.addActionListener(e -> handle(a));
            buttons.add(b);
        }

        JPanel north = new JPanel(new GridLayout(2, 1));
        north.add(form);
        north.add(buttons);
        add(north, BorderLayout.NORTH);
        add(new JScrollPane(new JTable(model)), BorderLayout.CENTER);
        add(status, BorderLayout.SOUTH);
        refresh();
        setSize(600, 350);
    }

    private void handle(String action) {
        try {
            switch (action) {
                case "Insert":
                    try (PreparedStatement ps = con.prepareStatement("INSERT INTO student VALUES (?, ?, ?)")) {
                        ps.setInt(1, rollNumber());
                        ps.setString(2, name.getText().trim());
                        ps.setString(3, program.getText().trim());
                        ps.executeUpdate();
                    }
                    status.setText("Inserted");
                    break;
                case "Search":
                    try (PreparedStatement ps = con.prepareStatement("SELECT name, program FROM student WHERE roll = ?")) {
                        ps.setInt(1, rollNumber());
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) {
                                name.setText(rs.getString(1));
                                program.setText(rs.getString(2));
                                status.setText("Found");
                            } else {
                                status.setText("No student with that roll number");
                            }
                        }
                    }
                    break;
                case "Update":
                    try (PreparedStatement ps = con.prepareStatement("UPDATE student SET name = ?, program = ? WHERE roll = ?")) {
                        ps.setString(1, name.getText().trim());
                        ps.setString(2, program.getText().trim());
                        ps.setInt(3, rollNumber());
                        status.setText(ps.executeUpdate() == 1 ? "Updated" : "No such roll number");
                    }
                    break;
                case "Delete":
                    try (PreparedStatement ps = con.prepareStatement("DELETE FROM student WHERE roll = ?")) {
                        ps.setInt(1, rollNumber());
                        status.setText(ps.executeUpdate() == 1 ? "Deleted" : "No such roll number");
                    }
                    break;
                default:
                    roll.setText("");
                    name.setText("");
                    program.setText("");
                    status.setText(" ");
            }
            refresh();
        } catch (NumberFormatException e) {
            status.setText("Roll must be a whole number");
        } catch (SQLException e) {
            status.setText("Database error: " + e.getMessage().split("\n")[0]);
        }
    }

    private int rollNumber() {
        return Integer.parseInt(roll.getText().trim());
    }

    private void refresh() throws SQLException {
        model.setRowCount(0);                                   // clear the table
        try (Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT roll, name, program FROM student ORDER BY roll")) {
            while (rs.next()) {
                model.addRow(new Object[] {rs.getInt(1), rs.getString(2), rs.getString(3)});
            }
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            try {
                new aj_jdbc_swing_student_form().setVisible(true);
            } catch (SQLException e) {
                JOptionPane.showMessageDialog(null, "Cannot connect: " + e.getMessage());
            }
        });
    }
}
