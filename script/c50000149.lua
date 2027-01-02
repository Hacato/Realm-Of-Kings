--The Omnitrix
local s,id=GetID()
local OMNI_KID=50000148
local SET_OMNI=0x707
s.listed_names={OMNI_KID}
s.listed_series={SET_OMNI}
function s.initial_effect(c)
    --Equip only to a monster originally named The Omni-Kid.
    aux.AddEquipProcedure(c,nil,function(c) return c:IsOriginalCode(OMNI_KID) end)
    --Transform the equipped Omni-Kid into a Rank 4 Omni-Hero.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.xyztg)
    e1:SetOperation(s.xyzop)
    c:RegisterEffect(e1)
    --Banish a spent form to recover the Omni-Kid and the watch.
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,{id,1})
    e2:SetCost(s.rmcost)
    e2:SetTarget(s.recotg)
    e2:SetOperation(s.recoop)
    c:RegisterEffect(e2)
end
function s.xyzfilter(c,e,tp,mc)
    return c:IsType(TYPE_XYZ) and c:IsRank(4) and c:IsSetCard(SET_OMNI)
        and mc:IsCanBeXyzMaterial(c,tp)
        and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end
function s.matfilter(mc,tp)
    if not (mc and mc:IsFaceup() and mc:IsControler(tp) and mc:IsOriginalCode(OMNI_KID)) then return false end
    local pg=aux.GetMustBeMaterialGroup(tp,Group.FromCards(mc),tp,nil,nil,REASON_XYZ)
    return #pg==0 or (#pg==1 and pg:IsContains(mc))
end
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
    local mc=e:GetHandler():GetEquipTarget()
    if chk==0 then return s.matfilter(mc,tp) and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mc) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    local mc=c:GetEquipTarget()
    if not s.matfilter(mc,tp) or mc:IsImmuneToEffect(e) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sc=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mc):GetFirst()
    if not sc then return end
    sc:SetMaterial(Group.FromCards(mc))
    -- Attach the equip before moving its target; otherwise the core immediately sends
    -- an equip whose target becomes Xyz Material to the GY by game mechanics.
    Duel.Overlay(sc,c)
    Duel.Overlay(sc,mc)
    if Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then
        sc:CompleteProcedure()
    end
end
function s.rmfilter(c)
    return c:IsSetCard(SET_OMNI) and c:IsMonster() and c:IsAbleToRemoveAsCost()
end
function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.recofilter(c,e,tp)
    return c:IsCode(OMNI_KID) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.recotg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToHand() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.recofilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.recoop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.recofilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
    if sc and Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)>0 and c:IsRelateToEffect(e) then
        Duel.BreakEffect()
        Duel.SendtoHand(c,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,c)
    end
end
