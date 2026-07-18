package com.iqb.module.tag.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("t_problem_tag")
public class ProblemTag {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long problemId;
    private Long tagId;

    @TableLogic
    private Integer isDeleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}
