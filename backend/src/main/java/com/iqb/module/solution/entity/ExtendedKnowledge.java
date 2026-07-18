package com.iqb.module.solution.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("t_extended_knowledge")
public class ExtendedKnowledge {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long solutionId;
    private String typeCode;
    private Integer sortOrder;
    private String title;
    private String description;
    private String payload;

    @TableLogic
    private Integer isDeleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
}
