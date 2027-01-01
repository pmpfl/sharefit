# Security

Please report security problems privately, with **Report a vulnerability** in the Security tab of this repository,
not in a public issue.

sharefit opens no network ports, handles no passwords and needs no admin rights. Apple's Screen Sharing does the
connection and the login. sharefit checks whether Apple's `ScreensharingAgent` process is running, and changes the
display layout of the logged-in user.

Only the latest version gets fixes.
