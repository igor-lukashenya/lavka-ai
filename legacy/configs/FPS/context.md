# FPS (Filter Predicate System) Context

## Overview
FPS is an internal library project focused on creating an extensible filter predicate system. The main goal is to allow applications to define custom filter operators while maintaining backward compatibility and following industry best practices.

## Key Requirements
- **Extensibility**: Allow adding new custom filter operators
- **Registration System**: Global configuration for custom operators  
- **Backward Compatibility**: Minimal breaking changes to existing implementations
- **Predicate Translation**: Custom operators should translate to predicates
- **Multi-Project Support**: Other projects should be able to register their own operators

## Tech Stack
- **Backend**: .NET/C# (likely targeting .NET 6+ for modern features)
- **Pattern**: Library/Framework design 
- **Architecture**: Plugin/Extension pattern with registration system
- **Database**: Expression trees for predicate translation

## Important Context for Agents
- Focus on **plugin architecture** and **extension patterns**
- Consider **decorator pattern** or **strategy pattern** for operators
- Use **factory pattern** for operator registration and creation
- Implement **expression trees** for predicate compilation
- Follow **.NET library design guidelines**
- Consider **dependency injection** for operator registration

## Active Initiatives
- **Investigation Phase**: Research industry best practices for extensible filter systems
- **Design Phase**: Architecture design for operator registration system
- **POC Phase**: Proof of concept implementation
- **Integration Phase**: Testing with existing projects

## Architecture Considerations
- **Operator Interface**: Define common interface for all filter operators
- **Registration System**: Global registry for custom operators  
- **Expression Building**: Convert operators to LINQ expressions/predicates
- **Validation**: Ensure operators are properly formed and secure
- **Performance**: Compile expressions for optimal runtime performance
- **Serialization**: Support for saving/loading filter configurations

## Investigation Areas
- **Microsoft OData**: How they handle custom filter operators
- **Entity Framework**: Expression tree compilation patterns
- **AutoMapper**: Configuration and extension patterns
- **FluentValidation**: Rule registration and execution patterns
- **MediatR**: Pipeline and behavior registration patterns

## Notes
This project will serve as a foundation for multiple other projects that need custom filtering capabilities. The design must be robust, extensible, and maintainable.
