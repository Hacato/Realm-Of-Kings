-- Opt-in counter integration for restored Venom cards; stock Swamp's native event is preserved.
VenomArchive=VenomArchive or {}
local s=VenomArchive
function s.Swamp(tp)
    return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,54306223),tp,LOCATION_FZONE,LOCATION_FZONE,1,nil)
end
function s.Add(c,n,e,g)
    if not c or not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or not c:IsCanAddCounter(COUNTER_VENOM,n) then return false end
    local before=c:GetAttack()
    if not c:AddCounter(COUNTER_VENOM,n) then return false end
    if before>0 and c:GetAttack()==0 then
        if g then g:AddCard(c) else Duel.RaiseEvent(c,EVENT_CUSTOM+54306223,e,0,0,0,0) end
    end
    return true
end
function s.Distribute(e,tp,n)
    local zero=Group.CreateGroup()
    for i=1,n do
        local g=Duel.GetMatchingGroup(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,COUNTER_VENOM,1)
        if #g==0 then break end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
        local tc=g:Select(tp,1,1,nil):GetFirst()
        s.Add(tc,1,e,zero)
    end
    if #zero>0 then Duel.RaiseEvent(zero,EVENT_CUSTOM+54306223,e,0,0,0,0) end
end
function s.ReptileMaterial(c,fc,sumtype,tp)
    return c:IsRace(RACE_REPTILE,fc,sumtype,tp) or c:GetCounter(COUNTER_VENOM)>0
end
function s.AllReptile(tp)
    return not Duel.IsExistingMatchingCard(function(c) return c:IsFacedown() or not c:IsRace(RACE_REPTILE) end,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,nil)
end
