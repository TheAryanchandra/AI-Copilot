package com.aicopilot.common.event;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class DocumentUploadedEvent {
    private Integer documentId;
    private Integer userId;
    private String documentName;
    private String filePath;
    private String documentType;
    private Long fileSize;
    private Integer pageCount;
    private Long eventTimestamp;

    public DocumentUploadedEvent(Integer documentId, Integer userId, String documentName, String filePath, Long fileSize) {
        this.documentId = documentId;
        this.userId = userId;
        this.documentName = documentName;
        this.filePath = filePath;
        this.fileSize = fileSize;
        this.eventTimestamp = System.currentTimeMillis();
    }
}
