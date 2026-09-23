package tg.immo.api.media;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.util.Map;

@Service @RequiredArgsConstructor
public class MediaService {
    private static final long MAX_BYTES = 8L * 1024 * 1024;
    private final Cloudinary cloudinary;
    public String upload(MultipartFile file) throws IOException {
        if (file.isEmpty() || file.getSize() > MAX_BYTES || file.getContentType() == null || !file.getContentType().startsWith("image/"))
            throw new IllegalArgumentException("Image invalide (JPEG/PNG/WebP, 8 Mo maximum)");
        Map<?,?> result = cloudinary.uploader().upload(file.getBytes(), ObjectUtils.asMap("folder", "immo-togo", "resource_type", "image", "quality", "auto", "fetch_format", "auto"));
        return result.get("secure_url").toString();
    }
}
