--Fantasy Ritual
local s,id=GetID()
function s.initial_effect(c)
 local e=Ritual.CreateProc({handler=c,lvtype=RITPROC_GREATER,filter=aux.FilterBoolFunction(Card.IsCode,800000434),lv=8})
 c:RegisterEffect(e)
end
s.listed_names={800000434}
