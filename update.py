import glob, os, re

readme = open("README.md").read()
for section, folder in [("Casks", "Casks"), ("Formulae", "Formula")]:
    programs = []
    for f in sorted(glob.glob(f"{folder}/*.rb")):
        rb = open(f).read()
        names = re.findall(r'name\s+"(.+?)"', rb) or [os.path.basename(f)[:-3]]  # formulae have no name stanza
        homepages = re.findall(r'homepage\s+"(.+?)"', rb)
        if names and homepages:
            programs.append(f"- [{names[0]}]({homepages[0]})")
    if programs:
        readme = re.sub(
            rf"(## {section}\n)\n[\s\S]*?(?=\n## |\Z)",
            rf"\1\n" + "\n".join(programs) + "\n",
            readme,
        )
open("README.md", "w").write(readme)
