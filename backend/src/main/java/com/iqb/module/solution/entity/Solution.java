package com.iqb.module.solution.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@TableName("t_solution")
public class Solution {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long problemId;
    private String title;
    private String content;
    private String language;
    private String timeComplexity;
    private String spaceComplexity;
    private String approach;
    private Integer sortOrder;

    @TableLogic
    private Integer isDeleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    @TableField(exist = false)
    private List<KeyPoint> keyPoints;

    @TableField(exist = false)
    private List<FollowUp> followUps;

    @TableField(exist = false)
    private List<ExtendedKnowledge> extendedKnowledge;
}
