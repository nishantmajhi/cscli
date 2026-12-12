/* Course: CSC409 Advanced Java Programming
 * Unit 2 and 3: GUI and event handling lab - a simple calculator
 * GridLayout keypad, one ActionListener shared by all buttons using action commands,
 * and keyboard input. Supports + - * / evaluated left to right.
 * Run: java aj_swing_calculator.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.awt.event.KeyAdapter;
import java.awt.event.KeyEvent;

class aj_swing_calculator extends JFrame implements ActionListener {
    private static final String KEYS = "789/456*123-0C=+";
    private final JTextField display = new JTextField("0");
    private double accumulator = 0;
    private String pendingOp = "=";
    private boolean startNew = true;

    aj_swing_calculator() {
        super("Calculator");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        display.setEditable(false);
        display.setHorizontalAlignment(JTextField.RIGHT);
        display.setFont(new Font(Font.MONOSPACED, Font.BOLD, 22));

        JPanel keys = new JPanel(new GridLayout(4, 4, 4, 4));
        for (char ch : KEYS.toCharArray()) {
            JButton b = new JButton(String.valueOf(ch));
            b.setActionCommand(String.valueOf(ch));   // the command identifies the button
            b.addActionListener(this);                // one listener for every button
            keys.add(b);
        }
        // Typing on the keyboard sends the same commands (Enter means '=')
        display.addKeyListener(new KeyAdapter() {
            @Override
            public void keyTyped(KeyEvent e) {
                char ch = e.getKeyChar() == '\n' ? '=' : Character.toUpperCase(e.getKeyChar());
                if (KEYS.indexOf(ch) >= 0) {
                    handle(String.valueOf(ch));
                }
            }
        });
        add(display, BorderLayout.NORTH);
        add(keys, BorderLayout.CENTER);
        setSize(260, 300);
    }

    @Override
    public void actionPerformed(ActionEvent e) {
        handle(e.getActionCommand());
        display.requestFocusInWindow();               // keep keyboard input working
    }

    private void handle(String cmd) {
        if (Character.isDigit(cmd.charAt(0))) {
            display.setText(startNew ? cmd : display.getText() + cmd);
            startNew = false;
        } else if (cmd.equals("C")) {
            accumulator = 0;
            pendingOp = "=";
            startNew = true;
            display.setText("0");
        } else {                                      // an operator or '='
            double x = Double.parseDouble(display.getText());
            switch (pendingOp) {
                case "+": accumulator += x; break;
                case "-": accumulator -= x; break;
                case "*": accumulator *= x; break;
                case "/": accumulator = (x == 0) ? Double.NaN : accumulator / x; break;
                default:  accumulator = x;
            }
            if (Double.isNaN(accumulator)) {
                display.setText("Error");
                accumulator = 0;
                pendingOp = "=";
                startNew = true;
                return;
            }
            display.setText(format(accumulator));
            pendingOp = cmd;
            startNew = true;
        }
    }

    private static String format(double d) {
        return d == Math.rint(d) ? String.valueOf((long) d) : String.valueOf(d);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_calculator().setVisible(true));
    }
}
