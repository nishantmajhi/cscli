/* Course: CSC409 Advanced Java Programming
 * Unit 6: JavaFX UI Controls - Label, TextField, Button, RadioButton (ToggleGroup),
 * CheckBox, Hyperlink, Menu (MenuBar/MenuItem), Tooltip and FileChooser, in a small
 * registration form whose summary is shown when Register is pressed.
 * Run: java --module-path <javafx-sdk>/lib --add-modules javafx.controls aj_javafx_controls.java
 */
import java.io.File;
import javafx.application.Application;
import javafx.geometry.Insets;
import javafx.scene.Scene;
import javafx.scene.control.*;
import javafx.scene.layout.BorderPane;
import javafx.scene.layout.GridPane;
import javafx.scene.layout.HBox;
import javafx.stage.FileChooser;
import javafx.stage.Stage;

public class aj_javafx_controls extends Application {
    @Override
    public void start(Stage stage) {
        TextField name = new TextField();
        name.setPromptText("Full name");
        name.setTooltip(new Tooltip("Enter your name as in your registration card"));

        ToggleGroup gender = new ToggleGroup();             // makes the radio buttons exclusive
        RadioButton male = new RadioButton("Male");
        RadioButton female = new RadioButton("Female");
        male.setToggleGroup(gender);
        female.setToggleGroup(gender);
        male.setSelected(true);

        CheckBox hostel = new CheckBox("Needs hostel");
        Label photoLabel = new Label("No photo chosen");
        Button choose = new Button("Choose photo...");
        choose.setOnAction(e -> {
            FileChooser fc = new FileChooser();
            fc.setTitle("Select photo");
            fc.getExtensionFilters().add(new FileChooser.ExtensionFilter("Images", "*.png", "*.jpg"));
            File f = fc.showOpenDialog(stage);
            if (f != null) {
                photoLabel.setText(f.getName());
            }
        });

        Hyperlink link = new Hyperlink("Read the rules");
        link.setOnAction(e -> getHostServices().showDocument("https://tu.edu.np"));

        Label summary = new Label();
        Button register = new Button("Register");
        register.setTooltip(new Tooltip("Submit the form"));
        register.setOnAction(e -> summary.setText("Registered: " + name.getText()
                + ", " + ((RadioButton) gender.getSelectedToggle()).getText()
                + (hostel.isSelected() ? ", hostel" : ", no hostel") + ", photo: " + photoLabel.getText()));

        // Menu bar with menus and items
        MenuItem clear = new MenuItem("Clear");
        clear.setOnAction(e -> { name.clear(); hostel.setSelected(false); summary.setText(""); });
        MenuItem exit = new MenuItem("Exit");
        exit.setOnAction(e -> stage.close());
        Menu file = new Menu("File");
        file.getItems().addAll(clear, new SeparatorMenuItem(), exit);
        Menu help = new Menu("Help");
        MenuItem about = new MenuItem("About");
        about.setOnAction(e -> new Alert(Alert.AlertType.INFORMATION, "CSC409 JavaFX controls demo").showAndWait());
        help.getItems().add(about);
        MenuBar menuBar = new MenuBar(file, help);

        GridPane form = new GridPane();
        form.setHgap(10);
        form.setVgap(10);
        form.setPadding(new Insets(15));
        form.addRow(0, new Label("Name:"), name);
        form.addRow(1, new Label("Gender:"), new HBox(10, male, female));
        form.addRow(2, new Label("Hostel:"), hostel);
        form.addRow(3, new Label("Photo:"), new HBox(10, choose, photoLabel));
        form.addRow(4, link, register);
        form.add(summary, 0, 5, 2, 1);                      // spans two columns

        BorderPane root = new BorderPane(form);
        root.setTop(menuBar);
        stage.setScene(new Scene(root, 480, 330));
        stage.setTitle("JavaFX Controls");
        stage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
