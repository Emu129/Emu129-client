import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import fr.emu129.infrastructure.lang.script.ScriptReader;
import fr.emu129.infrastructure.lang.script.SwfScriptWriter;

/**
 * Écrit les livres d'une saison Temporis (EMU129-395), que le client lit dans data/docs : un texte de tools/season-documents
 * donne un livre du même nom, « langue_numéro_version ». Changer un texte demande une nouvelle version, ici et dans le module.
 *
 * <pre>
 * javac -d classes emu129/emu-infrastructure/src/main/java/fr/emu129/infrastructure/lang/script/*.java
 * java -cp classes tools/CompileDocument.java tools/season-documents client/data/docs
 * </pre>
 */
public class CompileDocument {

    public static void main(String[] arguments) throws IOException {
        try (var texts = Files.newDirectoryStream(Path.of(arguments[0]), "*.txt")) {
            for (Path text : texts) {
                Files.write(Path.of(arguments[1], text.getFileName().toString().replace(".txt", ".swf")),
                        SwfScriptWriter.write(ScriptReader.read(Files.readString(text))));
            }
        }
    }
}
