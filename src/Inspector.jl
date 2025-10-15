module Inspector
using REPL.TerminalMenus: RadioMenu, request

export i

####### UTILITY
function convert_object_to_string(object::Any)
    entry_as_string = string(object)
    if occursin("\n", entry_as_string)
            entry_as_string = filter(c -> c != '\n', entry_as_string)
            entry_as_string = filter(c -> c != '\r', entry_as_string)
            entry_as_string = filter(c -> c != '\t', entry_as_string)
    end
    if length(entry_as_string) > 80
            entry_as_string = entry_as_string[1:80] * "..."
    end
    return entry_as_string
end

####### VIEWS
function view_basic(object::Any, io::IO=stdout)
    printstyled(io, "Typeof: $(typeof(object))\n", color=:blue)
    printstyled(io, "Value: $(convert_object_to_string(object))\n", color=:green)
end

function views(obj::Any)
    return [view_basic]
end

####### NAVIGATIONS
struct NavigationEntry
    name::String
    shortname::String
    func::Function
end

function navigations(object::Any)
    return [navigation_structural]
end

function navigation_structural(object::Any)
    f_names = fieldnames(typeof(object))
    result = []
    for (an_index, a_name) in enumerate(f_names)
        shortname = string(a_name)
        if isdefined(object, f_names[an_index])
            entry_as_string = convert_object_to_string(getproperty(object, f_names[an_index]))
            item_name = join([shortname, " -> ", entry_as_string])
            push!(result, NavigationEntry(item_name, shortname, ()->getproperty(object, f_names[an_index])))
        end
    end
    return result
end

function navigation_structural(object::Vector)
    result = []
    for ind in 1:length(object)
        shortname = join(["[", string(ind), "]"])
        item_name = join([shortname, " -> ", convert_object_to_string(object[ind])])
        push!(result, NavigationEntry(item_name, shortname, ()->object[ind]))
    end
    return result
end

####### PUBLIC API
function i(object::Any; path::Vector{Any}=Any[], io::IO=stdout)
    printstyled(io, '='^20, "\n", color=:yellow)

    names_in_path = map(q->q[3], path)
    if !isempty(names_in_path)
        printed_path = join(names_in_path, ".")
        printstyled("root.$printed_path\n", color = :blue)
    end

    for view in views(object)
        view(object, io)
        println(io)
    end

    # Do not print navigation if output is not a terminal
    io == stdout || return

    items = []
    for nav in navigations(object)
        items = vcat(items, nav(object))
    end

    if isempty(items)
        isempty(path) && return
        items = ["Back"]
        menu = RadioMenu(items, pagesize = 5)
        choice = request("Jumping to...", menu)

        return i(path[end][1]; path=path[1:end-1])
    end

    if !isempty(path)
        items = vcat([NavigationEntry("-= back =-", "", ()->path[end][1])], items)
    end
    menu = RadioMenu([i.name for i in items], pagesize = 10)
    choice = request("Jumping to...", menu)
    choice == -1 && return

    new_object = items[choice].func()
    shortname = items[choice].shortname
    selection = items[choice].name
    selection == "-= back =-" && return return i(path[end][1]; path=path[1:end-1])
    i(new_object; path=vcat(path, [(object, selection, shortname)]))
end

end
