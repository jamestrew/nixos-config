#!/usr/bin/env python3
"""
Quick validation script for skills - minimal version
"""

import sys
import os
import re
import yaml
from pathlib import Path


class CodexMetadataLoader(yaml.SafeLoader):
    pass


# Codex uses YAML 1.2 booleans. PyYAML also treats yes/no and on/off as booleans.
CodexMetadataLoader.add_constructor(
    'tag:yaml.org,2002:bool',
    lambda loader, node: {'true': True, 'false': False}.get(
        node.value.lower(), node.value
    ),
)


def read_codex_invocation(metadata_path):
    try:
        content = metadata_path.read_text(encoding='utf-8')
    except FileNotFoundError:
        return True

    metadata = yaml.load(content, Loader=CodexMetadataLoader)
    if not isinstance(metadata, dict):
        raise ValueError("expected a YAML mapping")

    policy = metadata.get('policy', {})
    if not isinstance(policy, dict):
        raise ValueError("policy must be a mapping")

    allow_implicit = policy.get('allow_implicit_invocation', True)
    if not isinstance(allow_implicit, bool):
        raise ValueError("policy.allow_implicit_invocation must be a bool")
    return allow_implicit


def validate_skill(skill_path):
    """Basic validation of a skill"""
    skill_path = Path(skill_path)

    # Check SKILL.md exists
    skill_md = skill_path / 'SKILL.md'
    if not skill_md.exists():
        return False, "SKILL.md not found"

    # Read and validate frontmatter
    content = skill_md.read_text()
    if not content.startswith('---'):
        return False, "No YAML frontmatter found"

    # Extract frontmatter
    match = re.match(r'^---\n(.*?)\n---', content, re.DOTALL)
    if not match:
        return False, "Invalid frontmatter format"

    frontmatter_text = match.group(1)

    # Parse YAML frontmatter
    try:
        frontmatter = yaml.safe_load(frontmatter_text)
        if not isinstance(frontmatter, dict):
            return False, "Frontmatter must be a YAML dictionary"
    except yaml.YAMLError as e:
        return False, f"Invalid YAML in frontmatter: {e}"

    # Define allowed properties
    ALLOWED_PROPERTIES = {'name', 'description', 'license', 'allowed-tools', 'metadata', 'compatibility', 'disable-model-invocation', 'argument-hint'}

    for key, expected_type in (('disable-model-invocation', bool), ('argument-hint', str)):
        if key in frontmatter and not isinstance(frontmatter[key], expected_type):
            return False, f"{key} must be a {expected_type.__name__}"

    # Check for unexpected properties (excluding nested keys under metadata)
    unexpected_keys = set(frontmatter.keys()) - ALLOWED_PROPERTIES
    if unexpected_keys:
        return False, (
            f"Unexpected key(s) in SKILL.md frontmatter: {', '.join(sorted(unexpected_keys))}. "
            f"Allowed properties are: {', '.join(sorted(ALLOWED_PROPERTIES))}"
        )

    # Check required fields
    if 'name' not in frontmatter:
        return False, "Missing 'name' in frontmatter"
    if 'description' not in frontmatter:
        return False, "Missing 'description' in frontmatter"

    # Extract name for validation
    name = frontmatter.get('name', '')
    if not isinstance(name, str):
        return False, f"Name must be a string, got {type(name).__name__}"
    name = name.strip()
    if name:
        # Check naming convention (kebab-case: lowercase with hyphens)
        if not re.match(r'^[a-z0-9-]+$', name):
            return False, f"Name '{name}' should be kebab-case (lowercase letters, digits, and hyphens only)"
        if name.startswith('-') or name.endswith('-') or '--' in name:
            return False, f"Name '{name}' cannot start/end with hyphen or contain consecutive hyphens"
        # Check name length (max 64 characters per spec)
        if len(name) > 64:
            return False, f"Name is too long ({len(name)} characters). Maximum is 64 characters."

    # Extract and validate description
    description = frontmatter.get('description', '')
    if not isinstance(description, str):
        return False, f"Description must be a string, got {type(description).__name__}"
    description = description.strip()
    if description:
        # Check for angle brackets
        if '<' in description or '>' in description:
            return False, "Description cannot contain angle brackets (< or >)"
        # Check description length (max 1024 characters per spec)
        if len(description) > 1024:
            return False, f"Description is too long ({len(description)} characters). Maximum is 1024 characters."

    # Validate compatibility field if present (optional)
    compatibility = frontmatter.get('compatibility', '')
    if compatibility:
        if not isinstance(compatibility, str):
            return False, f"Compatibility must be a string, got {type(compatibility).__name__}"
        if len(compatibility) > 500:
            return False, f"Compatibility is too long ({len(compatibility)} characters). Maximum is 500 characters."

    metadata_path = skill_path / 'agents' / 'openai.yaml'
    try:
        codex_allows_implicit = read_codex_invocation(metadata_path)
    except (OSError, ValueError, yaml.YAMLError) as e:
        return False, f"Invalid agents/openai.yaml: {e}"

    claude_allows_implicit = not frontmatter.get('disable-model-invocation', False)
    if claude_allows_implicit != codex_allows_implicit:
        return False, (
            "Invocation settings disagree between SKILL.md and agents/openai.yaml. "
            "For explicit invocation, set disable-model-invocation: true and "
            "policy.allow_implicit_invocation: false. For automatic invocation, "
            "omit both settings or use false and true, respectively."
        )

    return True, "Skill is valid!"

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python quick_validate.py <skill_directory>")
        sys.exit(1)
    
    valid, message = validate_skill(sys.argv[1])
    print(message)
    sys.exit(0 if valid else 1)
