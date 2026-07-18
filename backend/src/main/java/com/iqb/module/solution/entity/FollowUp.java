package com.iqb.module.solution.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@TableName("t_follow_up")
public class FollowUp {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long solutionId;
    private Long parentId;
    private Integer depth;
    private Integer sortOrder;
    private String triggerContext;
    private String question;
    private String hint;
    private String referenceAnswer;
    private String difficulty;

    @TableLogic
    private Integer isDeleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    @TableField(exist = false)
    private List<FollowUp> children;
}
