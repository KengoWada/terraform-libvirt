.PHONY: init
init:
	@echo "Initializing project..."
	@mkdir -p {images,.ssh}
	@terraform init

.PHONY: download-iso
download-iso:
	@echo "Downloading ISO..."
	@wget -O images/$(iso_name) $(iso_url)

.PHONY: ssh-key
ssh-key:
	@echo "Generating SSH key..."
	@ssh-keygen -t ed25519 -C "$(ssh_key_comment)" -f .ssh/$(ssh_key_name)
