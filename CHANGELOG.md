# Changelog

All notable changes to the Packer template for creating GraphDB AMIs will be documented in this file.

## 1.10.0

- Updated default Ubuntu version to 26.04 LTS (Resolute Raccoon)
- Changed the shell provisioner `execute_command` to `sudo env {{ .Vars }} bash` so environment variables are passed reliably with `sudo-rs`, the default `sudo` on Ubuntu 26.04
- Moved all build staging (uploaded files, GraphDB download and extraction) from `/tmp` to `/var/tmp`. On Ubuntu 26.04 `/tmp` is tmpfs, too small on the default build instances to unzip GraphDB

## 1.9.0

- Fixed provisioner retries failing after a partial successful run: switched config/env/service file placement in `1-setup.sh` and `3-install-graphdb.sh` from `mv` to `cp` so a retry doesn't fail on an already-consumed `/tmp` source (GDB-15087)
- Guarded GraphDB user creation and install steps in `3-install-graphdb.sh` to be safe to rerun on a provisioner retry
- Added `Acquire::Retries` and timeout options to `apt-get` calls to tolerate transient Ubuntu mirror errors (503s)
- Moved cleanup of the staged `/tmp` files to the end of the last provisioner script

## 1.8.0

- Updated the GraphDB cluster proxy service to use an env file similar to the main GraphDB service
- Added manifest post-processor to create a manifest JSON with the AMI IDs
- Renamed the pkr.hcl files to follow a naming convention closer to Terraform
- Replaced hardcoded ssh_username values with the corresponding variable
- Added retry count variable for the build provisioner
- Added a security hardening script that disables modules susceptible to attacks (copy fail, dirty flag)
- Separated the shell scripts to be in stages (setup, hardening, graphdb)
- Restructured the build provisioner
- Updated the setup script to be more robust during retries
- Narrowed down the AMI filters to be more specific and to use the correct architecture
- Moved the AMI filters inside the source blocks to make use of the region awareness

## 1.7.0

- Updated Ubuntu version to 24.04 LTS
- Updated Java version to temurin-21-jdk

## 1.6.0

- Disabled the GraphDB JS plugin by default (GDB-11622)

## 1.5.0

- Restructured the sources and grouped the variables
- Increased default GraphDB version to 10.6.1
- Renamed some variables for clarity
  - `gdb_version` is now named `graphdb_version`
  - `source_ami_name_filter_x86-64` is now named `source_ami_name_filter_x86_64`
  - `iam_instance_profile` is now named `build_iam_instance_profile`
- Added new configuration variables
  - `access_key` and `secret_key` for static credentials authentication
  - `shared_credentials_file` and `shared_credentials_file_profile`
  - `source_ami_owners_x86_64` and `source_ami_owners_arm64` for filtering the source AMI owners
  - `skip_create_ami` to avoid packaging and publishing the AMIs
  - `ami_org_arns` and `ami_ou_arns` for additional access control
  - `ami_tags` and `build_tags` for extra AMI tags
  - `build_region` to specify the exact region where AMIs are built
  - `build_assign_public_ip_address`, `build_security_group_cidrs` and `build_security_group_source_public_ip` to control the public access
    to the build EC2 instances
  - `user_data_file` to provide custom user data script
  - `ssh_interface` and `ssh_username` to control how remote access is established

## 1.4.0

- Installed cloudwatch agent and its needed configurations to be able to push metrics
- Added editorconfig to the project
- Added `yq` utility
- Moved variables block to variables.pkr.hcl
- Moved plugins block to plugins.pkr.hcl
- Moved build block to build.pkr.hcl
- Updated README.md
- Added `ssh_clear_authorized_keys` in favor of shredding them in the installation script.

## 1.3.0

- Tuned GraphDB's max RAM percentage to allow bigger heap sizes
- Limited the cluster proxy to 1GB heap at most
- Configured GraphDB logs to be within GraphDB's data directory
- Updated the directory structure under /var/opt/graphdb/
- Properly configured the home directories of GraphDB and its proxy
- Removed provisioning of graphdb.properties
- Added `ebs_optimized` to be true
- Added `encrypt_boot` to be false
- Added shredding of `/root/.ssh/authorized_keys` and `/home/ubuntu/.ssh/authorized_keys`

## 1.2.0

- Added new configuration for AMI groups `ami_groups`
- Changed `ssh_interface` to `session_manager`
- Added `iam_instance_profile` variable required from the `session_manager`
- Added `Build_Timestamp` tag to the AMIs

## 1.1.0

- Added parallel building of `arm64` and `amd64` based AMIs
- Added AWS cli to be installed based on the architecture
- Added new variables for `arm64` instance type and source AMI
- Renamed `build_instance_type` and `build_instance_type` variables
- Added default values for `source_ami_name_filter_arm64` and `source_ami_name_filter_x86-64`
- Changed default instance type for x86-64 to `t3.small`
- Added tags to the AMIs

## 1.0.0

- Initial release of the Packer template.
- Added configuration to create GraphDB AMIs on AWS.
- Added basic provisioning with installation scripts.
- Added customizable instance type, region, VPC, and subnet.
- Added README.md with usage instructions.
- Added CONTRIBUTING.md
- Added CHANGELOG.md
