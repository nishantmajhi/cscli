/* Course: CSC409 Advanced Java Programming
 * Unit 2: Swing class hierarchy, components and containers
 * JFrame -> content pane -> JPanel (container) holding JLabel/JButton (components),
 * custom drawing in paintComponent(), and creating the GUI on the event dispatch thread.
 * Run: java aj_swing_first_frame.java   (opens a window; prints the JFrame class hierarchy)
 */
import javax.swing.*;
import java.awt.*;

class aj_swing_first_frame extends JFrame {
    // A custom component: override paintComponent to draw on it
    static class DrawingPanel extends JPanel {
        DrawingPanel() { setPreferredSize(new Dimension(300, 120)); }

        @Override
        protected void paintComponent(Graphics g) {
            super.paintComponent(g);                  // paints the background first
            g.setColor(Color.ORANGE);
            g.fillOval(20, 20, 80, 80);
            g.setColor(Color.BLACK);
            g.drawString("Drawn with Graphics", 120, 65);
        }
    }

    aj_swing_first_frame() {
        super("My First Swing Frame");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        JPanel top = new JPanel();                    // FlowLayout by default
        top.add(new JLabel("A JLabel"));
        JButton button = new JButton("Click me");
        button.addActionListener(e -> JOptionPane.showMessageDialog(this, "Button clicked"));
        top.add(button);

        // Hierarchy: JFrame > content pane (BorderLayout) > panels > components
        add(top, BorderLayout.NORTH);
        add(new DrawingPanel(), BorderLayout.CENTER);
        pack();                                       // size the frame to fit its contents
        setLocationRelativeTo(null);                  // centre on the screen
    }

    public static void main(String[] args) {
        System.out.println("JFrame class hierarchy:");
        for (Class<?> c = JFrame.class; c != null; c = c.getSuperclass()) {
            System.out.println("  " + c.getName());
        }
        // Swing is not thread-safe: build and show the GUI on the event dispatch thread
        SwingUtilities.invokeLater(() -> new aj_swing_first_frame().setVisible(true));
    }
}
