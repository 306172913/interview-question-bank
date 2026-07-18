package com.iqb.module.problem.entity;

import com.baomidou.mybatisplus.annotation.*;
import com.iqb.module.tag.entity.Tag;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@TableName("t_problem")
public class Problem {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String title;
    private String description;
    /** JSON array: [{project, version, className, line, label}] */
    private String sourceLinks;
    private String difficulty;
    private Integer weight;
    private String status;
    private Long authorId;
    private Integer viewCount;

    @TableLogic
    private Integer isDeleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    @TableField(exist = false)
    private List<Tag> tags;

    @TableField(exist = false)
    private Integer solutionCount;
}
