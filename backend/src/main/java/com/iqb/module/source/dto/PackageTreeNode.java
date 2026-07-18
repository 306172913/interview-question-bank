package com.iqb.module.source.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.ArrayList;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class PackageTreeNode {
    private String fullName;
    private String name;
    private String type; // "package" or "class"
    private List<PackageTreeNode> children = new ArrayList<>();

    public PackageTreeNode(String fullName, String name, String type) {
        this.fullName = fullName;
        this.name = name;
        this.type = type;
    }
}
