/* Course: CSC409 Advanced Java Programming
 * Unit 3: Handling Mouse Events - MouseListener, MouseMotionListener and MouseWheelListener
 * A scribble pad: drag to draw, click to drop a dot, right click to clear, wheel to
 * change pen size. The status bar shows each event and the pointer position.
 * Run: java aj_event_mouse.java   (opens a window)
 */
import javax.swing.*;
import java.awt.*;
import java.awt.event.*;
import java.util.ArrayList;
import java.util.List;

class aj_event_mouse extends JFrame {
    private final List<int[]> dots = new ArrayList<>();   // x, y, size
    private final JLabel status = new JLabel(" ");
    private int pen = 6;

    aj_event_mouse() {
        super("Mouse Events - drag to draw");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        JPanel pad = new JPanel() {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                g.setColor(Color.DARK_GRAY);
                for (int[] d : dots) {
                    g.fillOval(d[0] - d[2] / 2, d[1] - d[2] / 2, d[2], d[2]);
                }
            }
        };
        pad.setBackground(Color.WHITE);

        pad.addMouseListener(new MouseListener() {          // all five methods must be written
            @Override public void mouseClicked(MouseEvent e) {
                if (SwingUtilities.isRightMouseButton(e)) {
                    dots.clear();
                } else {
                    dots.add(new int[] {e.getX(), e.getY(), pen * 2});
                }
                pad.repaint();
                show("clicked " + e.getClickCount() + "x", e);
            }
            @Override public void mousePressed(MouseEvent e)  { show("pressed", e); }
            @Override public void mouseReleased(MouseEvent e) { show("released", e); }
            @Override public void mouseEntered(MouseEvent e)  { show("entered", e); }
            @Override public void mouseExited(MouseEvent e)   { status.setText("mouse exited the pad"); }
        });
        pad.addMouseMotionListener(new MouseMotionListener() {
            @Override public void mouseDragged(MouseEvent e) {
                dots.add(new int[] {e.getX(), e.getY(), pen});
                pad.repaint();
                show("dragged", e);
            }
            @Override public void mouseMoved(MouseEvent e) { show("moved", e); }
        });
        pad.addMouseWheelListener(e -> {
            pen = Math.max(2, Math.min(30, pen - e.getWheelRotation()));
            status.setText("pen size = " + pen);
        });

        add(pad, BorderLayout.CENTER);
        add(status, BorderLayout.SOUTH);
        setSize(450, 320);
    }

    private void show(String what, MouseEvent e) {
        status.setText(what + " at (" + e.getX() + ", " + e.getY() + ") button " + e.getButton());
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_event_mouse().setVisible(true));
    }
}
