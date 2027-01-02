--Dangerous Portal Machine Type-777
local s,id=GetID()
function s.initial_effect(c)
    --Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
    --Destroy and Special Summon
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.destg)
    e1:SetOperation(s.desop)
    c:RegisterEffect(e1)
end
s.listed_names={211040008}
s.listed_series={0x0f7a}
function s.desfilter(c,e,tp)
    return (c:IsSetCard(0x0f7a) or c:IsCode(67048711)) and c:IsDestructable() and (c:IsFaceup() or c:IsControler(tp))
end
function s.sphandfilter(c,e,tp)
    return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.spexfilter(c,e,tp)
    return c:IsCode(211040008) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SPECIAL,tp,false,false)
end

function s.destroyfilter(c,e,tp)
 if not s.desfilter(c,e,tp) then return false end
 local hg=Duel.GetMatchingGroup(s.sphandfilter,tp,LOCATION_HAND,0,nil,e,tp)
 if #hg>0 and Duel.GetMZoneCount(tp,c)>0 then return true end
 return Duel.IsExistingMatchingCard(function(sc) return sc:IsCode(211040008)
  and Duel.GetLocationCountFromEx(tp,tp,c,sc)>0 and sc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SPECIAL,tp,false,false) end,tp,LOCATION_EXTRA,0,1,nil)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    local dg=Duel.GetMatchingGroup(s.destroyfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c,e,tp)
    if chk==0 then
        return #dg>0
    end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,LOCATION_ONFIELD)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_EXTRA)
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local dg=Duel.SelectMatchingCard(tp,s.destroyfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c,e,tp)
    if #dg>0 then
        Duel.HintSelection(dg)
        if Duel.Destroy(dg,REASON_EFFECT)>0 then
            Duel.BreakEffect()
            local g=Group.CreateGroup()
            local g1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetMatchingGroup(s.sphandfilter,tp,LOCATION_HAND,0,nil,e,tp) or Group.CreateGroup()
            local g2=Duel.GetMatchingGroup(s.spexfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
            g:Merge(g1)
            g:Merge(g2)
            if #g==0 then return end
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
            local sg=g:Select(tp,1,1,nil)
            local sc=sg:GetFirst()
            if sc then
                if sc:IsLocation(LOCATION_EXTRA) then
                    Duel.SpecialSummon(sc,SUMMON_TYPE_SPECIAL,tp,tp,false,false,POS_FACEUP)
                else
                    Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
                end
            end
        end
    end
end