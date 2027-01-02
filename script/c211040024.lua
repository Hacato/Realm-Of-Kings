--Pink Gadget
local s,id=GetID()
function s.initial_effect(c)
    --Link Summon
    c:EnableReviveLimit()
    Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_MACHINE),2,3)
    --Special Summon Level 4 Machine from GY + Equip 1 Machine to another monster you control
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
    -- Destruction replacement effect for monsters equipped with "Gadget" while this card is face-up
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e2:SetCode(EFFECT_DESTROY_REPLACE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,{id,1})
    e2:SetTarget(s.reptg2)
    e2:SetValue(s.repval2)
    e2:SetOperation(s.repop2)
    c:RegisterEffect(e2)
end

function s.spfilter(c,e,tp)
    return c:IsRace(RACE_MACHINE) and c:IsLevel(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.eqfilter(c,tp)
    return c:IsFaceup() and c:IsRace(RACE_MACHINE) and (c:IsControler(1-tp) or Duel.IsExistingMatchingCard(s.targetfilter,tp,LOCATION_MZONE,0,1,c))
end
function s.targetfilter(c)
    return c:IsFaceup()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
            and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
            and Duel.IsExistingMatchingCard(s.targetfilter,tp,LOCATION_MZONE,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
    Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,0,LOCATION_MZONE)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local spg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
    if #spg>0 and Duel.SpecialSummon(spg,0,tp,tp,false,false,POS_FACEUP)>0 then
        Duel.BreakEffect()
        if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
        local eqc=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp):GetFirst()
        if not eqc then return end
        Duel.HintSelection(eqc)
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
        local tc=Duel.SelectMatchingCard(tp,function(c) return s.targetfilter(c) and c~=eqc end,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
        if not tc then return end
        Duel.HintSelection(tc)
        if not Duel.Equip(tp,eqc,tc,false) then return end
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_EQUIP_LIMIT)
        e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e1:SetValue(function(e,c) return c==tc end)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        eqc:RegisterEffect(e1)
    end
end

-- New protection logic provided by the Link Monster
function s.gadgetfilter(c)
    return c:IsOriginalType(TYPE_MONSTER) and c:IsSetCard(0x51)
        and c:IsFaceup() and c:IsDestructable() and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
end
function s.repfilter2(c)
    return c:IsLocation(LOCATION_MZONE) and c:GetEquipGroup():IsExists(s.gadgetfilter,1,nil)
end
function s.reptg2(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=eg:Filter(s.repfilter2,nil)
    if chk==0 then return #g>0 end
    if not Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
    local tc=g:Select(tp,1,1,nil):GetFirst()
    local sg=tc:GetEquipGroup():Filter(s.gadgetfilter,nil):Select(tp,1,1,nil)
    local rc=sg:GetFirst()
    e:SetLabelObject(tc)
    tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_CHAIN,0,1)
    rc:RegisterFlagEffect(id+1000000,RESET_EVENT|RESETS_STANDARD|RESET_CHAIN,0,1)
    return true
end
function s.repval2(e,c)
    return c==e:GetLabelObject()
end
function s.repop2(e,tp,eg,ep,ev,re,r,rp)
    local tc=e:GetLabelObject()
    if not tc then return end
    local g=tc:GetEquipGroup():Filter(function(c) return c:GetFlagEffect(id+1000000)>0 end,nil)
    for c in aux.Next(g) do c:ResetFlagEffect(id+1000000) end
    tc:ResetFlagEffect(id)
    Duel.Destroy(g,REASON_EFFECT|REASON_REPLACE)
end
