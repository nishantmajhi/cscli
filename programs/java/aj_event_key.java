/* Course: CSC409 Advanced Java Programming
 * Unit 3: Handling Key Events - KeyListener (keyPressed, keyReleased, keyTyped)
 * Shows the key code, key character and modifiers of each key, and moves a square
 * with the arrow keys. keyTyped gives characters; keyPressed gives virtual key codes.
 * Run: java aj_event_key.java   (opens a window; click it and press keys)
 */
import javax.swing.*;
import java.awt.*;
import java.awt.event.KeyEvent;
import java.awt.event.KeyListener;

class aj_event_key extends JFrame implements KeyListener {
    private final JLabel info = new JLabel("Press any key", SwingConstants.CENTER);
    private int x = 150;
    private int y = 80;
    private final JPanel canvas = new JPanel() {
        @Override
        protected void paintComponent(Graphics g) {
            super.paintComponent(g);
            g.setColor(Color.MAGENTA);
            g.fillRect(x, y, 30, 30);
        }
    };

    aj_event_key() {
        super("Key Events");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        canvas.setFocusable(true);              // only the focused component gets key events
        canvas.addKeyListener(this);
        add(canvas, BorderLayout.CENTER);
        add(info, BorderLayout.SOUTH);
        setSize(360, 260);
    }

    @Override
    public void keyPressed(KeyEvent e) {
        int code = e.getKeyCode();
        switch (code) {
            case KeyEvent.VK_LEFT:  x -= 10; break;
            case KeyEvent.VK_RIGHT: x += 10; break;
            case KeyEvent.VK_UP:    y -= 10; break;
            case KeyEvent.VK_DOWN:  y += 10; break;
            default: break;
        }
        String mods = KeyEvent.getModifiersExText(e.getModifiersEx());
        info.setText("Pressed: " + KeyEvent.getKeyText(code) + " (code " + code + ")"
                + (mods.isEmpty() ? "" : " with " + mods));
        canvas.repaint();
    }

    @Override
    public void keyReleased(KeyEvent e) {
        System.out.println("released " + KeyEvent.getKeyText(e.getKeyCode()));
    }

    @Override
    public void keyTyped(KeyEvent e) {
        System.out.println("typed '" + e.getKeyChar() + "'");   // only for character keys
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            aj_event_key f = new aj_event_key();
            f.setVisible(true);
            f.canvas.requestFocusInWindow();
        });
    }
}
