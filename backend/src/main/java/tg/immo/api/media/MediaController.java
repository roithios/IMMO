package tg.immo.api.media;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.util.Map;

@RestController @RequestMapping("/api/owner/media") @RequiredArgsConstructor
public class MediaController {
    private final MediaService service;
    @PostMapping("/images") @ResponseStatus(HttpStatus.CREATED)
    public Map<String,String> upload(@RequestPart("file") MultipartFile file) throws IOException { return Map.of("url", service.upload(file)); }
}
