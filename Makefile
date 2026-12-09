rebuild:
	ansible-playbook playbooks/teardown.yml
	ansible-playbook playbooks/site.yml

up:
	ansible-playbook playbooks/site.yml
