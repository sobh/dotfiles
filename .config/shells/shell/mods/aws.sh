# Switch between AWS Profiles
awsp() {
	local profile
	profile=$(aws configure list-profiles | fzf)
	if [ -n "$profile" ]; then
		export AWS_PROFILE="$profile"
		echo "Switched to AWS Profile: $AWS_PROFILE"
	else
		echo "Current AWS Profile: $AWS_PROFILE"
	fi
}
