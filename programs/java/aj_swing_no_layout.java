/* Course: CSC409 Advanced Java Programming
 * Unit 2: Layout Management - no layout (absolute positioning)
 * setLayout(null) and setBounds(x, y, width, height) on every component: a simple
 * login form that does not adapt when the window is resized.
 * Run: java aj_swing_no_layout.java   (opens a window; try admin / admin123)
 */
import javax.swing.*;

class aj_swing_no_layout extends JFrame {
    aj_swing_no_layout() {
        super("Null Layout Login");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLayout(null);                                  // no layout manager

        JLabel userLabel = new JLabel("Username:");
        userLabel.setBounds(20, 20, 80, 25);
        JTextField userField = new JTextField();
        userField.setBounds(110, 20, 160, 25);
        JLabel passLabel = new JLabel("Password:");
        passLabel.setBounds(20, 55, 80, 25);
        JPasswordField passField = new JPasswordField();
        passField.setBounds(110, 55, 160, 25);
        JButton login = new JButton("Login");
        login.setBounds(110, 95, 80, 28);
        JLabel status = new JLabel(" ");
        status.setBounds(20, 135, 260, 25);

        login.addActionListener(e -> {
            boolean ok = userField.getText().equals("admin")
                    && new String(passField.getPassword()).equals("admin123");
            status.setText(ok ? "Login successful" : "Invalid username or password");
        });

        add(userLabel);
        add(userField);
        add(passLabel);
        add(passField);
        add(login);
        add(status);
        setSize(310, 210);
        setResizable(false);                              // absolute positions do not adapt
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_no_layout().setVisible(true));
    }
}
