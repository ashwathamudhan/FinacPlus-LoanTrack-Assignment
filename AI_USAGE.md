# AI Usage – LoanTrack

## 1. Overview

AI tools were used as learning assistants and technical guides throughout
this assignment. My main objective was to understand the implementation,
complete the requirements, and develop practical DevOps skills.

I used AI to organize the project, stay focused, track my progress,
understand technical concepts, and troubleshoot issues during implementation.

## 2. Tools Used

- **ChatGPT (OpenAI):** Learning, project planning and technical guidance.
- **GitHub Copilot:** Code suggestions and configuration assistance.
- **Google Gemini:** Technical references and alternative explanations.

## 3. AI Usage Summary

| Task                        | Tool                    | Accepted as-is                                 | What I changed and why                                                    |
| --------------------------- | ----------------------- | ---------------------------------------------- | ------------------------------------------------------------------------- |
| Assignment analysis         | ChatGPT                 | Requirement explanations                       | Organized the case study into manageable tasks.                           |
| Project planning            | ChatGPT                 | Stage-wise roadmap                             | Divided the work into 12 stages to track progress and stay focused.       |
| Application development     | ChatGPT, GitHub Copilot | Code structure and suggestions                 | Reviewed and adapted the code to project requirements.                    |
| Docker and Docker Compose   | ChatGPT, GitHub Copilot | Configuration references                       | Adjusted ports, networking and environment configurations.                |
| Kubernetes                  | ChatGPT, Gemini         | Concept explanations and YAML references       | Modified probes, services and deployment configurations based on testing. |
| Testing and troubleshooting | ChatGPT, Gemini         | Diagnostic approaches and test cases           | Executed commands, reviewed actual outputs and applied suitable fixes.    |
| Deployment automation       | ChatGPT, GitHub Copilot | Bash scripting guidance                        | Adapted the script to my Windows and Minikube environment.                |
| Documentation               | ChatGPT, Gemini         | Documentation structure and writing assistance | Updated the content using actual implementation details and evidence.     |

## 4. Where AI Guidance Was Misleading

### Git Branching Workflow

During the initial stages, AI guidance led me towards merging changes
directly into `main` instead of following the required integration workflow.
After reviewing the assignment requirements, I corrected my approach and
followed the feature branch → develop → main workflow through pull requests.

### Kubernetes Troubleshooting

AI sometimes suggested deleting a problematic pod as an immediate solution.
However, deleting a pod without understanding the issue could cause downtime
or data loss if persistent storage is not configured correctly.

I learned to inspect pod status, events, logs and storage before performing
such operations, rather than blindly executing suggested commands.

## 5. My Approach to Using AI

- Understand the purpose of commands and configurations before execution.
- Review AI-generated code and modify it wherever necessary.
- Verify suggestions against assignment requirements and actual outputs.
- Use terminal logs and test results to identify and resolve issues.
- Maintain genuine screenshots and troubleshooting evidence.
- Avoid blindly copying commands, especially destructive operations.

## 6. Conclusion

AI helped me learn faster, organize my work and overcome technical challenges.
I performed the implementation, deployment, testing and verification myself
with AI assistance.

My goal was not just to complete the assignment, but to understand the system
and be able to explain, troubleshoot and modify it independently.
