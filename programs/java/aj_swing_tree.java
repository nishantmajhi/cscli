/* Course: CSC409 Advanced Java Programming
 * Unit 2: Trees - JTree with DefaultMutableTreeNode and DefaultTreeModel
 * A course/semester/subject hierarchy; selecting a node shows its path, and nodes can
 * be added under the selected node at run time.
 * Run: java aj_swing_tree.java   (opens a window)
 */
import javax.swing.*;
import javax.swing.tree.DefaultMutableTreeNode;
import javax.swing.tree.DefaultTreeModel;
import javax.swing.tree.TreePath;
import javax.swing.tree.TreeSelectionModel;
import java.awt.*;

class aj_swing_tree extends JFrame {
    aj_swing_tree() {
        super("JTree Demo");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        DefaultMutableTreeNode root = new DefaultMutableTreeNode("BSc CSIT");
        String[][] semesters = {
            {"Semester V", "Design and Analysis of Algorithms", "System Analysis and Design"},
            {"Semester VII", "Advanced Java Programming", "Data Warehousing and Data Mining"},
            {"Semester VIII", "Distributed Networking", "Mobile Application Development"}};
        for (String[] sem : semesters) {
            DefaultMutableTreeNode semNode = new DefaultMutableTreeNode(sem[0]);
            for (int i = 1; i < sem.length; i++) {
                semNode.add(new DefaultMutableTreeNode(sem[i]));
            }
            root.add(semNode);
        }
        DefaultTreeModel model = new DefaultTreeModel(root);
        JTree tree = new JTree(model);
        tree.getSelectionModel().setSelectionMode(TreeSelectionModel.SINGLE_TREE_SELECTION);

        JLabel info = new JLabel(" ");
        tree.addTreeSelectionListener(e -> {
            TreePath path = e.getNewLeadSelectionPath();
            if (path != null) {
                DefaultMutableTreeNode node = (DefaultMutableTreeNode) path.getLastPathComponent();
                info.setText((node.isLeaf() ? "Subject: " : "Folder: ") + path);
            }
        });

        JTextField name = new JTextField(15);
        JButton add = new JButton("Add child");
        add.addActionListener(e -> {
            DefaultMutableTreeNode parent = (DefaultMutableTreeNode) tree.getLastSelectedPathComponent();
            if (parent == null || name.getText().trim().isEmpty()) {
                return;
            }
            DefaultMutableTreeNode child = new DefaultMutableTreeNode(name.getText());
            model.insertNodeInto(child, parent, parent.getChildCount());   // also notifies the tree
            tree.scrollPathToVisible(new TreePath(child.getPath()));
            name.setText("");
        });
        JPanel controls = new JPanel();
        controls.add(name);
        controls.add(add);

        add(new JScrollPane(tree), BorderLayout.CENTER);
        add(controls, BorderLayout.NORTH);
        add(info, BorderLayout.SOUTH);
        setSize(450, 320);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new aj_swing_tree().setVisible(true));
    }
}
